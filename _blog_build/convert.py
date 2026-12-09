"""Convert one saved notebook and publish its extracted images."""
import argparse
import json
import re
import subprocess
import sys
from pathlib import Path
from tempfile import TemporaryDirectory

from prepare_figures import attach_block_attributes, prepare


def finish_markdown(text, image_url, stem, site_asset_links):
    image = r'(!\[(?:\\.|[^\]\\\n])*\]\()'
    text = re.sub(image + r'\./nbconvert-assets/', rf'\g<1>{image_url}/{stem}/', text)
    text = re.sub(image + r'[^)]*/blog/assets/images/', rf'\g<1>{image_url}/', text)
    text = re.sub(r'\x1b\[[0-9;]*[mK]', '', text)
    if site_asset_links:
        text = text.replace('(./assets', '(/assets')
    else:
        text = re.sub(r'(!\[[^\]]*\]\(|<img[^>]* src=")\.?/assets/images/',
                      rf'\g<1>{image_url}/', text)

    in_raw = False
    lines = []
    if text and not text.endswith('\n'):
        text += '\n'
    for line in text.splitlines(keepends=True):
        marker = line.rstrip('\r\n')
        if marker == '{% raw %}':
            in_raw = True
        if in_raw:
            line = line.replace('<', '&lt;').replace('>', '&gt;')
        if marker == '{% endraw %}':
            in_raw = False
        lines.append(line)
    return attach_block_attributes(''.join(lines))


def convert(source, images_dir, image_url, site_asset_links, markdown_filters=()):
    source = source.resolve()
    template = Path(__file__).with_name('custom_markdown.tpl').resolve()
    notebook = json.loads(source.read_text())
    prepare(notebook)
    # Stage on the destination filesystem so the final replace is atomic.
    with TemporaryDirectory(prefix='.nbconvert-', dir=source.parent) as directory:
        stage = Path(directory)
        prepared = stage / source.name
        prepared.write_text(json.dumps(notebook))
        subprocess.run([
            sys.executable, '-m', 'nbconvert', str(prepared), '--to=markdown',
            f'--template-file={template}', f'--output-dir={stage}',
            '--HTMLExporter.sanitize_html=true',
            "--TagRemovePreprocessor.remove_cell_tags=['skip_markdown']",
            "--TagRemovePreprocessor.remove_input_tags=['remove_input']",
            "--TagRemovePreprocessor.remove_all_outputs_tags=['remove_output']",
            '--NbConvertApp.output_files_dir=./nbconvert-assets',
            '--ExtractOutputPreprocessor.output_filename_template=fig_{cell_index}_{index}{extension}',
        ], cwd=source.parent.parent, check=True)
        markdown = prepared.with_suffix('.md')
        text = finish_markdown(markdown.read_text(), image_url.rstrip('/'),
                               source.stem, site_asset_links)
        for script in markdown_filters:
            text = subprocess.run([script.resolve()], cwd=source.parent, input=text,
                                  stdout=subprocess.PIPE, encoding='utf-8', check=True).stdout
        markdown.write_text(text)
        assets = stage / 'nbconvert-assets'
        if assets.is_dir():
            destination = images_dir / source.stem
            destination.mkdir(parents=True, exist_ok=True)
            subprocess.run(['rsync', '-rc', f'{assets}/', f'{destination}/'], check=True)
        markdown.replace(source.with_suffix('.md'))


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('notebook', type=Path)
    parser.add_argument('images_dir', type=Path)
    parser.add_argument('image_url')
    parser.add_argument('--site-asset-links', action='store_true')
    parser.add_argument('--markdown-filter', type=Path, action='append', default=[],
                        help='Executable that filters Markdown on stdin/stdout (repeatable)')
    args = parser.parse_args()
    convert(args.notebook, args.images_dir, args.image_url, args.site_asset_links, args.markdown_filter)

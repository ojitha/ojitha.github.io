{%- extends 'markdown/index.md.j2' -%}

{% macro figure_image(markdown, output, default_alt) -%}
{% if output.metadata.figure_attributes is defined %}
{{ markdown | trim | replace('![' ~ default_alt ~ '](', '![' ~ (output.metadata.figure_alt | default(default_alt)) ~ '](', 1) }}{{ output.metadata.figure_attributes }}
{% else %}{{ markdown }}{% endif %}
{%- endmacro %}

{% block data_png %}{{ figure_image(super(), output, 'png') }}{% endblock %}

{% block data_jpg %}{{ figure_image(super(), output, 'jpeg') }}{% endblock %}

{% block data_svg %}{{ figure_image(super(), output, 'svg') }}{% endblock %}

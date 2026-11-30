{#- Sinal da operação: BUY = +1, SELL = -1, qualquer outro valor = 0.
    Multiplicado por quantidade e valor para obter a posição líquida (BUY - SELL). -#}
{% macro operation_sign(operation_column) -%}
    case upper({{ operation_column }})
        when 'BUY'  then 1
        when 'SELL' then -1
        else 0
    end
{%- endmacro %}

function quoted = shell_quote(value)
  quoted = ['''',strrep(value,'''','''"''"'''),''''];
endfunction

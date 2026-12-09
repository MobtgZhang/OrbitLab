function options = defaults(options, template)
  if (! isstruct(options) || ! isscalar(options))
    error('OrbitLab:InvalidOptions', 'Options must be a scalar structure');
  endif
  for key = fieldnames(template).'
    if (! isfield(options, key{1})), options.(key{1}) = template.(key{1}); endif
  endfor
endfunction

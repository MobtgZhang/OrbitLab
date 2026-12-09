function output = portable_data(input)
  output = input;
  if (isa(input,'function_handle'))
    output = func2str(input);
  elseif (isstruct(input))
    fields = fieldnames(input);
    for index = 1:numel(input)
      for key = fields.'
        output(index).(key{1}) = portable_data(input(index).(key{1}));
      endfor
    endfor
  elseif (iscell(input))
    output = cellfun(@portable_data,input,'UniformOutput',false);
  endif
endfunction

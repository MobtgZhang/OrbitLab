function view = line_view(id, title_text, x_label, y_label, x, y, labels, kind)
  if (nargin<8), kind = 'line'; endif
  if (nargin<7), labels = {}; endif
  if (! iscell(y)), y = num2cell(y,1); endif
  if (! iscell(x)), x = repmat({x},size(y)); endif
  view = struct('id',id,'title',title_text,'xlabel',x_label,'ylabel',y_label, ...
                'x',{x},'y',{y},'labels',{labels},'kind',kind);
endfunction

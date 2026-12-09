function view = map_view(id, title_text, x_label, y_label, x, y, values, color_label, kind)
  if (nargin<9), kind = 'heatmap'; endif
  view = struct('id',id,'title',title_text,'xlabel',x_label,'ylabel',y_label, ...
                'x',x,'y',y,'values',values,'color_label',color_label,'kind',kind);
endfunction

function axes_handle = render_view(figure_handle,specification,palette,position)
  if (nargin<4), clf(figure_handle); endif
  axes_handle = axes('Parent',figure_handle,'FontName','DejaVu Sans','FontSize',10);
  if (nargin==4), set(axes_handle,'Position',position); endif
  set(figure_handle,'Color',palette.background,'InvertHardcopy','off');
  colormap(axes_handle,viridis(128));
  hold(axes_handle,'on');
  kind = specification.kind;
  if (any(strcmp(kind,{'heatmap','contour','categories'})))
    if (strcmp(kind,'contour'))
      contourf(axes_handle,specification.x,specification.y,specification.values,16,'LineStyle','none');
    else
      image(axes_handle,'XData',specification.x,'YData',specification.y, ...
            'CData',specification.values,'CDataMapping','scaled');
    endif
    axis(axes_handle,'tight');
    set(axes_handle,'YDir','normal');
    if (strcmp(kind,'categories'))
      bounds = get(axes_handle,'Position');
      bounds(3) *= 0.79;
      set(axes_handle,'Position',bounds);
    endif
    bar = colorbar(axes_handle);
    ylabel(bar,specification.color_label,'Interpreter','none');
    set(bar,'XColor',palette.ink,'YColor',palette.ink,'FontName','DejaVu Sans');
    if (strcmp(kind,'categories'))
      count = numel(specification.categories);
      colormap(axes_handle,[0.31,0.36,0.44;palette.colors(1:count-1,:)]);
      clim(axes_handle,[-0.5,count-0.5]);
      label_data = [{'ytick',0:count-1},{'yticklabel',specification.categories}];
      set(bar,label_data{:});
    endif
    if (isfield(specification,'markers'))
      markers = specification.markers;
      plot(axes_handle,markers(:,1),markers(:,2),'w+','MarkerSize',7,'LineWidth',1.7);
      for index = 1:rows(markers)
        text(axes_handle,markers(index,1)+0.04,markers(index,2)+0.045,sprintf('L%d',index), ...
             'Color','white','FontWeight','bold');
      endfor
      axis(axes_handle,'equal');
      xlim(axes_handle,[min(specification.x),max(specification.x)]);
      ylim(axes_handle,[min(specification.y),max(specification.y)]);
    endif
  else
    handles = zeros(1,numel(specification.y));
    for index = 1:numel(specification.y)
      color_index = index;
      if (isfield(specification,'groups')), color_index = specification.groups(index); endif
      color = palette.colors(1+mod(color_index-1,rows(palette.colors)),:);
      x = specification.x{index};
      y = specification.y{index};
      properties = {'Color',color,'LineWidth',1.65};
      if (isfield(specification,'reference_series') && index==specification.reference_series)
        properties = {'Color',palette.ink,'LineWidth',1.65,'LineStyle','--'};
      endif
      switch kind
        case 'orbit3'
          handles(index) = plot3(axes_handle,x,y,specification.z{index},properties{:});
        case 'points'
          handles(index) = plot(axes_handle,x,y,'.',properties{:},'MarkerSize',10);
        otherwise
          handles(index) = plot(axes_handle,x,y,properties{:});
      endswitch
    endfor
    if (any(strcmp(kind,{'loglog','semilogy'}))), set(axes_handle,'YScale','log'); endif
    if (strcmp(kind,'loglog')), set(axes_handle,'XScale','log'); endif
    if (any(strcmp(kind,{'orbit','orbit3'}))), axis(axes_handle,'equal'); endif
    if (strcmp(kind,'orbit3'))
      view(axes_handle,35,24);
      zlabel(axes_handle,strrep(specification.xlabel,'x [','z ['),'Interpreter','none');
    endif
    labels = specification.labels;
    if (isfield(specification,'groups'))
      labels = {'Stable (backward)','Unstable (forward)'};
      handles = [handles(find(specification.groups==1,1)),handles(find(specification.groups==2,1))];
    endif
    if (! isempty(labels))
      key = legend(axes_handle,handles,labels,'Location','northeastoutside','Interpreter','none');
      set(key,'TextColor',palette.ink,'Color',palette.background,'EdgeColor',palette.grid,'FontSize',8.5);
    endif
    if (isfield(specification,'ticks'))
      set(axes_handle,'XTick',1:numel(specification.ticks),'XTickLabel',specification.ticks,'XTickLabelRotation',20);
      xlim(axes_handle,[0.5,numel(specification.ticks)+0.5]);
    endif
  endif
  set(axes_handle,'Color',palette.background,'XColor',palette.ink,'YColor',palette.ink, ...
      'ZColor',palette.ink,'GridColor',palette.grid,'GridAlpha',0.7,'Layer','top','Box','on');
  if (! any(strcmp(kind,{'heatmap','contour','categories'}))), grid(axes_handle,'on'); endif
  xlabel(axes_handle,specification.xlabel,'Interpreter','none');
  ylabel(axes_handle,specification.ylabel,'Interpreter','none');
  title(axes_handle,specification.title,'Interpreter','none','Color',palette.ink,'FontSize',12);
endfunction

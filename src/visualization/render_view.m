function axes_handle = render_view(figure_handle,specification,palette,position)
  if (nargin<4)
    clf(figure_handle);
    position = [0,0,1,1];
  endif
  axes_handle = render_panel(figure_handle,specification,palette,position,false);
endfunction

function axes_handle = render_panel(figure_handle,specification,palette,position,is_panel)
  if (isfield(specification,'panels'))
    axes_handle = [];
    for index = 1:numel(specification.panels)
      bounds = specification.panel_positions(index,:);
      bounds = [position(1:2)+bounds(1:2).*position(3:4),bounds(3:4).*position(3:4)];
      axes_handle = [axes_handle,render_panel(figure_handle,specification.panels{index},palette,bounds,true)];
    endfor
    if (isfield(specification,'shared_key'))
      axes_handle(end+1) = render_shared_key(figure_handle,specification.shared_key,palette,position);
    endif
    return;
  endif
  frame = position;
  kind = specification.kind;
  is_map = any(strcmp(kind,{'heatmap','contour','categories'}));
  if (!is_panel)
    bounds = [.091,.135,.873,.765];
    if (is_map), bounds = [.091,.135,.822,.765]; endif
    if (!is_map && !isempty(specification.labels) && !isfield(specification,'legend_location'))
      if (numel(specification.labels)<=5)
        bounds(4) = .704;
        specification.legend_location = 'page';
      else
        specification.legend_location = 'northeastoutside';
      endif
    endif
    position = [frame(1:2)+bounds(1:2).*frame(3:4),bounds(3:4).*frame(3:4)];
  endif
  font_size = 7.5;
  if (isfield(specification,'font_size')), font_size = specification.font_size; endif
  axes_handle = axes('Parent',figure_handle,'FontName','DejaVu Sans','FontSize',font_size,'Position',position);
  page_key = [];
  set(figure_handle,'Color',palette.background,'InvertHardcopy','off');
  colormap(axes_handle,viridis(128));
  hold(axes_handle,'on');
  if (is_map)
    values = specification.values;
    categorical = strcmp(kind,'categories');
    if (isfield(specification,'color_limits'))
      limits = specification.color_limits;
      map = viridis(127);
      if (isfield(specification,'heat_colormap')), map = specification.heat_colormap; endif
      step = diff(limits)/rows(map);
      mask = !isfinite(values);
      values = min(limits(2),max(limits(1),values));
      values(mask) = limits(1)-step;
      colormap(axes_handle,[0.18*palette.grid+0.82*palette.background;map]);
      clim(axes_handle,[limits(1)-step,limits(2)]);
    endif
    if (strcmp(kind,'contour'))
      contourf(axes_handle,specification.x,specification.y,values,16,'LineStyle','none');
    else
      image(axes_handle,'XData',specification.x,'YData',specification.y, ...
            'CData',values,'CDataMapping','scaled');
    endif
    axis(axes_handle,'tight');
    set(axes_handle,'YDir','normal');
    if (categorical)
      count = numel(specification.categories);
      colors = [0.31,0.36,0.44;palette.colors(1:count-1,:)];
      if (isfield(specification,'category_colors'))
        colors = specification.category_strength(:).*palette.colors(specification.category_colors,:) ...
                 +(1-specification.category_strength(:)).*palette.background;
      endif
      colormap(axes_handle,colors);
      clim(axes_handle,[-0.5,count-0.5]);
    endif
    if (!isfield(specification,'hide_colorbar'))
      if (categorical)
        bounds = get(axes_handle,'Position');
        bounds(3) *= 0.79;
        set(axes_handle,'Position',bounds);
      endif
      bar = colorbar(axes_handle);
      ylabel(bar,specification.color_label,'Interpreter','none');
      set(bar,'XColor',palette.ink,'YColor',palette.ink,'FontName','DejaVu Sans','FontSize',font_size);
      if (categorical)
        set(bar,'YTick',0:count-1,'YTickLabel',specification.categories);
      elseif (isfield(specification,'color_ticks'))
        set(bar,'YTick',specification.color_ticks);
      endif
    endif
    if (isfield(specification,'map_overlays'))
      for overlay = specification.map_overlays
        if (isfield(overlay,'color_index'))
          color = palette.colors(overlay.color_index,:);
        else
          color = palette.ink;
        endif
        strengthen_marks(plot(axes_handle,overlay.x,overlay.y,'Color',color,overlay.style{:}));
      endfor
    endif
    if (isfield(specification,'markers'))
      markers = specification.markers;
      plot(axes_handle,markers(:,1),markers(:,2),'w+','MarkerSize',7,'LineWidth',1.7);
      for index = 1:rows(markers)
        text(axes_handle,markers(index,1)+0.04,markers(index,2)+0.045,sprintf('L%d',index), ...
             'Color','white','FontWeight','bold');
      endfor
    endif
    if (isfield(specification,'markers') || isfield(specification,'equal_aspect'))
      axis(axes_handle,'equal');
      xlim(axes_handle,[min(specification.x),max(specification.x)]);
      ylim(axes_handle,[min(specification.y),max(specification.y)]);
    endif
    if (isfield(specification,'text_overlays'))
      for label = specification.text_overlays(:).'
        color = palette.ink;
        if (isfield(label,'color')), color = label.color; endif
        text(axes_handle,label.x,label.y,label.label,'Color',color,'FontSize',font_size, ...
             'Interpreter','none','HorizontalAlignment','center');
      endfor
    endif
  else
    if (isfield(specification,'fills'))
      for fill = specification.fills
        strength = 0.23;
        if (isfield(fill,'strength')), strength = fill.strength; endif
        color = strength*palette.colors(fill.color_index,:) + (1-strength)*palette.background;
        coordinates = {'XData',fill.x,'YData',fill.y};
        if (isfield(fill,'z')), coordinates = [coordinates,{'ZData',fill.z}]; endif
        patch('Parent',axes_handle,coordinates{:}, ...
              'FaceColor',color,'EdgeColor',palette.grid);
      endfor
    endif
    handles = zeros(1,numel(specification.y));
    for index = 1:numel(specification.y)
      color_index = index;
      if (isfield(specification,'groups')), color_index = specification.groups(index); endif
      if (isfield(specification,'color_indices')), color_index = specification.color_indices(index); endif
      color = palette.colors(1+mod(color_index-1,rows(palette.colors)),:);
      x = specification.x{index};
      y = specification.y{index};
      if (isempty(x) && isempty(y)), x = NaN; y = NaN; endif
      properties = {'Color',color,'LineWidth',1.85};
      if (isfield(specification,'reference_series') && any(index==specification.reference_series))
        properties = {'Color',palette.ink,'LineWidth',1.35,'LineStyle','--'};
      endif
      if (isfield(specification,'series_strength'))
        strength = specification.series_strength(index);
        color = strength*color + (1-strength)*palette.background;
        properties = [properties,{'Color',color}];
      endif
      if (isfield(specification,'series_style'))
        properties = [properties,specification.series_style{index}];
      endif
      switch kind
        case 'orbit3'
          z = specification.z{index};
          if (isempty(z)), z = NaN; endif
          handles(index) = plot3(axes_handle,x,y,z,properties{:});
        case 'points'
          handles(index) = plot(axes_handle,x,y,'.','MarkerSize',7,properties{:});
        otherwise
          handles(index) = plot(axes_handle,x,y,properties{:});
      endswitch
      strengthen_marks(handles(index));
    endfor
    if (any(strcmp(kind,{'loglog','semilogy'}))), set(axes_handle,'YScale','log'); endif
    if (any(strcmp(kind,{'loglog','semilogx'}))), set(axes_handle,'XScale','log'); endif
    if (any(strcmp(kind,{'orbit','orbit3'}))), axis(axes_handle,'equal'); endif
    if (strcmp(kind,'orbit3'))
      view(axes_handle,35,24);
      if (isfield(specification,'orthographic_view'))
        view(axes_handle,specification.orthographic_view);
      endif
      zlabel(axes_handle,strrep(specification.xlabel,'x [','z ['),'Interpreter','none');
    endif
    labels = specification.labels;
    if (isfield(specification,'groups'))
      labels = {'Stable (backward)','Unstable (forward)'};
      handles = [handles(find(specification.groups==1,1)),handles(find(specification.groups==2,1))];
    endif
    if (! isempty(labels))
      labeled = ! cellfun(@isempty,labels);
      if (any(labeled))
        location = 'northeast';
        if (isfield(specification,'legend_location')), location = specification.legend_location; endif
        key_size = 7;
        if (isfield(specification,'legend_size')), key_size = specification.legend_size; endif
        if (strcmp(location,'page'))
          page_key = struct('labels',{labels(labeled)},'font_size',key_size,'width',.81);
          page_key.rgb = get(handles(labeled),{'Color'});
          styles = get(handles(labeled),{'LineStyle','LineWidth','Marker','MarkerSize','MarkerFaceColor','MarkerEdgeColor'});
          properties = {'LineStyle','LineWidth','Marker','MarkerSize','MarkerFaceColor','MarkerEdgeColor'};
          page_key.styles = cellfun(@(row) reshape([properties;row],1,[]),num2cell(styles,2),'UniformOutput',false);
          page_key.copy_style = true;
        else
          key = legend(axes_handle,handles(labeled),labels(labeled),'Location',location,'Interpreter','none');
          set(key,'TextColor',palette.ink,'Color',palette.background,'EdgeColor',palette.grid,'FontSize',key_size,'Box','off');
        endif
      endif
    endif
    if (isfield(specification,'annotations'))
      annotation_size = 7;
      if (isfield(specification,'annotation_size')), annotation_size = specification.annotation_size; endif
      for annotation = specification.annotations
        point = annotation.position;
        point(end+1:3) = 0;
        alignment = 'center';
        if (isfield(annotation,'alignment')), alignment = annotation.alignment; endif
        vertical_alignment = 'middle';
        if (isfield(annotation,'vertical_alignment')), vertical_alignment = annotation.vertical_alignment; endif
        text(axes_handle,point(1),point(2),point(3),annotation.label,'Interpreter','none', ...
             'Color',get(handles(annotation.series),'Color'),'FontSize',annotation_size, ...
             'HorizontalAlignment',alignment,'VerticalAlignment',vertical_alignment);
      endfor
    endif
    if (isfield(specification,'ticks'))
      set(axes_handle,'XTick',1:numel(specification.ticks),'XTickLabel',specification.ticks,'XTickLabelRotation',20);
      xlim(axes_handle,[0.5,numel(specification.ticks)+0.5]);
    endif
  endif
  if (isfield(specification,'x_limits')), xlim(axes_handle,specification.x_limits); endif
  if (isfield(specification,'y_limits')), ylim(axes_handle,specification.y_limits); endif
  if (isfield(specification,'z_limits')), zlim(axes_handle,specification.z_limits); endif
  if (isfield(specification,'x_ticks')), set(axes_handle,'XTick',specification.x_ticks); endif
  if (isfield(specification,'x_tick_labels')), set(axes_handle,'XTickLabel',specification.x_tick_labels); endif
  if (isfield(specification,'y_ticks')), set(axes_handle,'YTick',specification.y_ticks); endif
  if (isfield(specification,'y_tick_labels')), set(axes_handle,'YTickLabel',specification.y_tick_labels); endif
  if (!isfield(specification,'x_ticks')), thin_log_ticks(axes_handle,'x',7); endif
  if (!isfield(specification,'y_ticks')), thin_log_ticks(axes_handle,'y',max(4,ceil(11*position(4)))); endif
  set(axes_handle,'Color',palette.background,'XColor',palette.ink,'YColor',palette.ink, ...
      'ZColor',palette.ink,'GridColor',palette.grid,'GridAlpha',0.7,'Layer','top','Box','on', ...
      'TickDir','out','TickLength',[.006,.015]);
  if (!is_map), grid(axes_handle,'on'); endif
  if (isfield(specification,'hide_grid')), grid(axes_handle,'off'); endif
  xlabel(axes_handle,specification.xlabel,'Interpreter','none','FontSize',font_size);
  ylabel(axes_handle,specification.ylabel,'Interpreter','none','FontSize',font_size);
  title_size = 8.5;
  if (isfield(specification,'title_size')), title_size = specification.title_size; endif
  title(axes_handle,specification.title,'Interpreter','none','Color',palette.ink,'FontSize',title_size,'FontWeight','normal');
  if (isfield(specification,'hide_frame'))
    axis(axes_handle,'off');
  endif
  if (!isempty(page_key))
    axes_handle(end+1) = render_shared_key(figure_handle,page_key,palette,frame);
  endif
endfunction

function strengthen_marks(handle)
  width = get(handle,'LineWidth');
  set(handle,'LineWidth',1.18*width);
  marker = get(handle,'Marker');
  if (!strcmp(marker,'none'))
    size_value = get(handle,'MarkerSize');
    if (strcmp(marker,'.'))
      set(handle,'MarkerSize',1.15*size_value);
    else
      set(handle,'MarkerSize',1.20*size_value,'LineWidth',max(1.05,1.18*width));
    endif
  endif
endfunction

function thin_log_ticks(handle,dimension,max_ticks)
  if (!strcmp(get(handle,[dimension,'scale']),'log')), return; endif
  limits = log10(get(handle,[dimension,'lim']));
  powers = ceil(limits(1)):floor(limits(2));
  if (numel(powers)>max_ticks)
    stride = ceil(numel(powers)/max_ticks);
    set(handle,[dimension,'tick'],10.^powers(1:stride:end));
  endif
endfunction

function key_axes = render_shared_key(figure_handle,key,palette,position)
  bounds = [position(1),position(2)+0.922*position(4),position(3),0.06*position(4)];
  key_axes = axes('Parent',figure_handle,'Position',bounds,'Visible','off', ...
                  'XLim',[0,1],'YLim',[0,1],'Color',palette.background,'FontName','DejaVu Sans');
  widths = cellfun(@numel,key.labels)+9;
  width = .76;
  sample_length = .038;
  if (isfield(key,'width'))
    width = key.width;
    sample_length = .025;
  endif
  starts = (1-width)/2+width*[0,cumsum(widths(1:end-1))]/sum(widths);
  font_size = 7;
  if (isfield(key,'font_size')), font_size = key.font_size; endif
  for index = 1:numel(key.labels)
    start = starts(index);
    if (isfield(key,'rgb'))
      color = key.rgb{index};
    else
      color = palette.colors(key.colors(index),:);
    endif
    if (isfield(key,'strengths'))
      color = key.strengths(index)*color+(1-key.strengths(index))*palette.background;
    endif
    style = key.styles{index};
    sample_x = start+sample_length*[0,.5,1];
    line_style = find(strcmp(style,'LineStyle'),1,'last');
    if (!isempty(line_style) && strcmp(style{line_style+1},'none')), sample_x = sample_x(2); endif
    sample = line(key_axes,sample_x,0.50*ones(size(sample_x)),'Color',color,'LineWidth',2,style{:});
    if (!isfield(key,'copy_style')), strengthen_marks(sample); endif
    text(key_axes,start+sample_length+.012,0.50,key.labels{index}, ...
         'Color',palette.ink,'FontSize',font_size,'Interpreter','none');
  endfor
endfunction

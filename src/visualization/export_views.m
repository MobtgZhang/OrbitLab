function export_views(specifications, directory, config)
  [figure_handle,restore_toolkit] = headless_figure();
  cleanup = onCleanup(@() close(figure_handle));
  palette = theme(config.theme);
  for index = 1:numel(specifications)
    specification = project_static(specifications{index});
    render_view(figure_handle,specification,palette);
    for format = config.formats(:).'
      extension = format{1};
      filename = fullfile(directory,[specification.id,'.',extension]);
      switch extension
        case 'png'
          print(figure_handle,filename,'-dpngcairo','-S2560,1600');
        case 'svg'
          print(figure_handle,filename,'-dsvg');
        case 'pdf'
          export_pdf(figure_handle,filename,specification);
        otherwise
          error('OrbitLab:InvalidFormat','Unknown figure format: %s',extension);
      endswitch
    endfor
  endfor
endfunction

function export_pdf(figure_handle,filename,specification)
  if (isfield(specification,'pdf_cairo_scale'))
    scale = specification.pdf_cairo_scale;
    font_handles = findobj(figure_handle,'-property','FontSize');
    marker_handles = findobj(figure_handle,'-property','MarkerSize');
    font_sizes = get(font_handles,{'FontSize'});
    marker_sizes = get(marker_handles,{'MarkerSize'});
    set(font_handles,{'FontSize'},num2cell(scale.font*cell2mat(font_sizes)));
    if (!isempty(marker_handles))
      set(marker_handles,{'MarkerSize'},num2cell(scale.marker*cell2mat(marker_sizes)));
    endif
    print(figure_handle,filename,'-dpdfcairo');
    set(font_handles,{'FontSize'},font_sizes);
    if (!isempty(marker_handles)), set(marker_handles,{'MarkerSize'},marker_sizes); endif
  else
    print(figure_handle,filename,'-dpdfcairo');
  endif
endfunction

function specification = project_static(specification)
  if (isfield(specification,'panels'))
    specification.panels = cellfun(@project_static,specification.panels,'UniformOutput',false);
  elseif (isfield(specification,'orthographic_view'))
    specification = project_orbit(specification);
  endif
endfunction

function specification = project_orbit(specification)
  camera = specification.orthographic_view;
  azimuth = camera(1);
  elevation = camera(2);
  screen_x = [cosd(azimuth);sind(azimuth);0];
  screen_y = [-sind(azimuth)*sind(elevation);cosd(azimuth)*sind(elevation);cosd(elevation)];
  for index = 1:numel(specification.x)
    points = [specification.x{index}(:),specification.y{index}(:),specification.z{index}(:)];
    specification.x{index} = points*screen_x;
    specification.y{index} = points*screen_y;
  endfor
  if (isfield(specification,'fills'))
    fills = specification.fills;
    for index = 1:numel(fills)
      points = [fills(index).x(:),fills(index).y(:),fills(index).z(:)];
      fills(index).x = points*screen_x;
      fills(index).y = points*screen_y;
    endfor
    specification.fills = rmfield(fills,'z');
  endif
  horizontal = vertcat(specification.x{:});
  vertical = vertcat(specification.y{:});
  if (isfield(specification,'annotations'))
    for index = 1:numel(specification.annotations)
      point = specification.annotations(index).position;
      point = [point*screen_x,point*screen_y];
      specification.annotations(index).position = point;
      horizontal(end+1) = point(1);
      vertical(end+1) = point(2);
    endfor
  endif
  specification.x_limits = padded_limits(horizontal);
  specification.y_limits = padded_limits(vertical);
  specification.kind = 'orbit';
  if (isfield(specification,'projection_unit'))
    specification.xlabel = ['Screen x [',specification.projection_unit,']'];
    specification.ylabel = ['Screen y [',specification.projection_unit,']'];
  endif
endfunction

function limits = padded_limits(values)
  limits = [min(values),max(values)];
  limits += 0.09*diff(limits)*[-1,1];
endfunction

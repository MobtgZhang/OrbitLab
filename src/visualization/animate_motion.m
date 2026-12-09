function video = animate_motion(motion,output,config)
  validateattributes(config.frames,{'numeric'},{'scalar','integer','>=',2});
  validateattributes(config.fps,{'numeric'},{'scalar','finite','positive'});
  if (system('ffmpeg -version >/dev/null 2>&1') != 0)
    error('OrbitLab:MissingFFmpeg','Install FFmpeg to export animations');
  endif
  directory = tempname();
  mkdir(directory);
  cleanup_frames = onCleanup(@() rmdir(directory,'s'));
  [figure_handle,restore_toolkit] = headless_figure();
  cleanup_figure = onCleanup(@() close(figure_handle));
  palette = theme(config.theme);
  axes_handle = axes('Parent',figure_handle,'FontName','DejaVu Sans');
  set(figure_handle,'Color',palette.background,'InvertHardcopy','off');
  set(axes_handle,'Color',palette.background,'XColor',palette.ink,'YColor',palette.ink, ...
      'GridColor',palette.grid,'Box','on');
  hold(axes_handle,'on');
  grid(axes_handle,'on');
  tracks = motion.tracks;
  all_positions = vertcat(tracks{:});
  dimensions = 1:2;
  if (range(all_positions(:,3))>1e-9*max(1,max(abs(all_positions(:)))))
    dimensions = 1:3;
    set(axes_handle,'ZColor',palette.ink);
    view(axes_handle,36,25);
    zlabel(axes_handle,sprintf('z [%s]',motion.units),'Interpreter','none');
  endif
  object = zeros(size(tracks));
  for index = 1:numel(tracks)
    track = tracks{index};
    color = palette.colors(1+mod(index-1,rows(palette.colors)),:);
    pale = (color+2*palette.background)/3;
    trail_style = {'Color',pale,'LineWidth',1.1};
    marker_style = {'Color',color,'MarkerFaceColor',color,'MarkerSize',7};
    if (numel(dimensions)==3)
      plot3(axes_handle,track(:,1),track(:,2),track(:,3),trail_style{:});
      object(index) = plot3(axes_handle,track(1,1),track(1,2),track(1,3),'o',marker_style{:});
    else
      plot(axes_handle,track(:,1),track(:,2),trail_style{:});
      object(index) = plot(axes_handle,track(1,1),track(1,2),'o',marker_style{:});
    endif
  endfor
  xlabel(axes_handle,sprintf('x [%s]',motion.units),'Interpreter','none');
  ylabel(axes_handle,sprintf('y [%s]',motion.units),'Interpreter','none');
  if (! isempty(motion.labels))
    key = legend(axes_handle,object,motion.labels,'Location','northeastoutside','Interpreter','none');
    set(key,'TextColor',palette.ink,'Color',palette.background,'FontSize',9);
  endif
  axis(axes_handle,'equal');
  lower = min(all_positions,[],1); upper = max(all_positions,[],1);
  padding = 0.075*max(upper-lower);
  if (padding == 0), padding = 1; endif
  lower -= padding; upper += padding;
  xlim(axes_handle,[lower(1),upper(1)]); ylim(axes_handle,[lower(2),upper(2)]);
  if (numel(dimensions)==3), zlim(axes_handle,[lower(3),upper(3)]); else, view(axes_handle,2); endif
  set(axes_handle,'Position',[0.12,0.16,0.55,0.69]);
  indices = round(linspace(1,numel(motion.t),config.frames));
  [~,name] = fileparts(output);
  time_unit = 'TU';
  if (isfield(motion,'time_unit')), time_unit = motion.time_unit; endif
  for frame = 1:config.frames
    sample = indices(frame);
    for index = 1:numel(tracks)
      point = tracks{index}(sample,:);
      set(object(index),'XData',point(1),'YData',point(2));
      if (numel(dimensions)==3), set(object(index),'ZData',point(3)); endif
    endfor
    title(axes_handle,sprintf('%s | %s | t = %.3g %s',name,motion.frame,motion.t(sample),time_unit), ...
          'Color',palette.ink,'Interpreter','none','FontSize',12);
    print(figure_handle,fullfile(directory,sprintf('frame_%05d.png',frame)),'-dpngcairo','-S720,450');
  endfor
  video = output;
  command = sprintf(['ffmpeg -v error -nostdin -y -framerate %.12g -start_number 1 -i %s ', ...
                     '-vf "pad=ceil(iw/2)*2:ceil(ih/2)*2" -c:v libx264 -threads 1 -pix_fmt yuv420p -movflags +faststart %s'], ...
                    config.fps,shell_quote(fullfile(directory,'frame_%05d.png')),shell_quote(video));
  [code,message] = system(command);
  if (code != 0), error('OrbitLab:AnimationFailed','FFmpeg: %s',message); endif
endfunction

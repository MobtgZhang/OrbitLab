function window = orbitlab_workbench()
  if (! any(strcmp(available_graphics_toolkits(),'qt')))
    error('OrbitLab:MissingQt','Open the workbench with the Octave desktop or octave --no-gui with a display');
  endif
  graphics_toolkit('qt');
  window = figure('Name','OrbitLab | Scientific Workbench','NumberTitle','off','MenuBar','none', ...
                  'ToolBar','none','Color','white','Position',[90,90,1200,700]);
  labs = lab_catalog();
  sidebar_left = 0.04;
  sidebar_width = 0.25;
  plot_frame = [0.325,0.10,0.635,0.735];
  label_row = [0.934,0.034];
  control_row = [0.878,0.050];
  gap = 0.012;
  run_width = 0.063;
  export_width = 0.105;
  lab_width = sidebar_width-gap-run_width;
  figure_width = plot_frame(3)-gap-export_width;
  label('Laboratory',sidebar_left,lab_width,label_row);
  label('Figure',plot_frame(1),figure_width,label_row);
  selector = uicontrol(window,'Style','popupmenu','Units','normalized', ...
                      'Position',[sidebar_left,control_row(1),lab_width,control_row(2)], ...
                      'String',labs,'Callback',@lab_changed);
  run_button = uicontrol(window,'Style','pushbutton','Units','normalized', ...
                         'Position',[sidebar_left+lab_width+gap,control_row(1),run_width,control_row(2)], ...
                         'String','Run','Callback',@run_selected);
  view_select = uicontrol(window,'Style','popupmenu','Units','normalized', ...
                          'Position',[plot_frame(1),control_row(1),figure_width,control_row(2)], ...
                          'String',{'Choose a figure'},'Callback',@show_selected);
  export = uicontrol(window,'Style','pushbutton','Units','normalized', ...
                     'Position',[plot_frame(1)+figure_width+gap,control_row(1),export_width,control_row(2)], ...
                     'String','Export PNG','Enable','off','Callback',@export_selected);
  label('Configuration (overrides as JSON)',sidebar_left,sidebar_width,[0.813,0.034]);
  edit = uicontrol(window,'Style','edit','Max',5,'Units','normalized', ...
                   'Position',[sidebar_left,0.43,sidebar_width,0.375], ...
                   'String','{}','HorizontalAlignment','left','FontName','monospace');
  label('Status',sidebar_left,sidebar_width,[0.39,0.034]);
  status = uicontrol(window,'Style','edit','Max',5,'Enable','inactive','Units','normalized', ...
                     'Position',[sidebar_left,0.08,sidebar_width,0.30], ...
                     'String','Ready','HorizontalAlignment','left','BackgroundColor','white');
  placeholder = uicontrol(window,'Style','text','Units','normalized','Position',plot_frame, ...
                          'String','Run a laboratory to display its figures.','BackgroundColor','white');
  display_axes = [];
  current = [];

  function label(caption,left,width,row)
    uicontrol(window,'Style','text','Units','normalized','Position',[left,row(1),width,row(2)], ...
             'String',caption,'HorizontalAlignment','left','BackgroundColor','white');
  endfunction

  function lab_changed(~,~)
    set(edit,'String','{}');
    set(status,'String','Ready');
  endfunction

  function run_selected(~,~)
    set(run_button,'Enable','off');
    set(status,'String','Computing...');
    drawnow();
    try
      raw = get(edit,'String');
      overrides = jsondecode(strjoin(cellstr(raw),newline));
      overrides.plot = false;
      current = orbitlab(labs{get(selector,'Value')},overrides);
      set(view_select,'String',cellfun(@(figure_spec) figure_spec.id,current.views,'UniformOutput',false),'Value',1);
      set(export,'Enable','on');
      show_selected();
      summary = cellfun(@(key) sprintf('%s  %.5g',key,current.metrics.(key)),fieldnames(current.metrics),'UniformOutput',false);
      set(status,'String',strjoin([{'Run complete'};summary(:)],newline));
    catch err
      set(status,'String',err.message);
    end_try_catch
    set(run_button,'Enable','on');
  endfunction

  function show_selected(varargin)
    if (isempty(current)), return; endif
    specification = current.views{get(view_select,'Value')};
    palette = theme(current.metadata.config.theme);
    set(placeholder,'Visible','off');
    delete(display_axes(ishandle(display_axes)));
    display_axes = render_view(window,specification,palette,plot_frame);
    if (has_spatial_panel(specification))
      rotate3d(window,'on');
    else
      rotate3d(window,'off');
    endif
  endfunction

  function export_selected(~,~)
    specification = current.views{get(view_select,'Value')};
    config = current.metadata.config;
    config.formats = {'png'};
    directory = fullfile(current.directory,'figures');
    export_views({specification},directory,config);
    set(status,'String',['Saved ',fullfile(directory,[specification.id,'.png'])]);
  endfunction
endfunction

function value = has_spatial_panel(specification)
  if (isfield(specification,'panels'))
    value = any(cellfun(@has_spatial_panel,specification.panels));
  else
    value = strcmp(specification.kind,'orbit3');
  endif
endfunction

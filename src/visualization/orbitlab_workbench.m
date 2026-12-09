function window = orbitlab_workbench()
  if (! any(strcmp(available_graphics_toolkits(),'qt')))
    error('OrbitLab:MissingQt','Open the workbench with the Octave desktop or octave --no-gui with a display');
  endif
  graphics_toolkit('qt');
  window = figure('Name','OrbitLab | Scientific Workbench','NumberTitle','off','MenuBar','none', ...
                  'ToolBar','none','Color','white','Position',[90,90,1200,700]);
  labs = lab_catalog();
  uicontrol(window,'Style','text','Units','normalized','Position',[0.04,0.925,0.24,0.04], ...
           'String','Laboratory','HorizontalAlignment','left','BackgroundColor','white');
  selector = uicontrol(window,'Style','popupmenu','Units','normalized','Position',[0.04,0.89,0.22,0.05], ...
                      'String',labs,'Callback',@lab_changed);
  run_button = uicontrol(window,'Style','pushbutton','Units','normalized','Position',[0.29,0.895,0.09,0.045], ...
                         'String','Run','Callback',@run_selected);
  view_select = uicontrol(window,'Style','popupmenu','Units','normalized','Position',[0.41,0.89,0.3,0.05], ...
                          'String',{'Choose a figure'},'Callback',@show_selected);
  export = uicontrol(window,'Style','pushbutton','Units','normalized','Position',[0.74,0.895,0.1,0.045], ...
                     'String','Export PNG','Enable','off','Callback',@export_selected);
  uicontrol(window,'Style','text','Units','normalized','Position',[0.04,0.834,0.21,0.035], ...
           'String','Configuration (overrides as JSON)','HorizontalAlignment','left','BackgroundColor','white');
  edit = uicontrol(window,'Style','edit','Max',5,'Units','normalized','Position',[0.04,0.43,0.22,0.39], ...
                   'String','{}','HorizontalAlignment','left','FontName','monospace');
  status = uicontrol(window,'Style','text','Units','normalized','Position',[0.04,0.08,0.22,0.31], ...
                     'String','Ready','HorizontalAlignment','left','BackgroundColor','white');
  display_axes = axes('Parent',window,'Units','normalized','Position',[0.35,0.14,0.59,0.64]);
  current = [];

  function lab_changed(~,~)
    set(edit,'String','{}');
    set(status,'String','Ready');
  endfunction

  function run_selected(~,~)
    set(run_button,'Enable','off');
    set(status,'String','Computing...');
    drawnow();
    cleanup = onCleanup(@() set(run_button,'Enable','on'));
    try
      raw = get(edit,'String');
      overrides = jsondecode(strjoin(cellstr(raw),newline));
      overrides.plot = false;
      current = orbitlab(labs{get(selector,'Value')},overrides);
      set(view_select,'String',cellfun(@(figure_spec) figure_spec.id,current.views,'UniformOutput',false),'Value',1);
      set(export,'Enable','on');
      show_selected();
      summary = cellfun(@(key) sprintf('%s  %.5g',key,current.metrics.(key)),fieldnames(current.metrics),'UniformOutput',false);
      set(status,'String',[{'Run complete'},summary(:).']);
    catch err
      set(status,'String',err.message);
    end_try_catch
  endfunction

  function show_selected(varargin)
    if (isempty(current)), return; endif
    specification = current.views{get(view_select,'Value')};
    palette = theme(current.metadata.config.theme);
    if (ishandle(display_axes)), delete(display_axes); endif
    display_axes = render_view(window,specification,palette,[0.35,0.14,0.55,0.64]);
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

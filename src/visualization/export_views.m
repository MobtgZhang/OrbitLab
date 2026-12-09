function export_views(specifications, directory, config)
  [figure_handle,restore_toolkit] = headless_figure();
  cleanup = onCleanup(@() close(figure_handle));
  palette = theme(config.theme);
  for index = 1:numel(specifications)
    specification = specifications{index};
    render_view(figure_handle,specification,palette);
    for format = config.formats(:).'
      extension = format{1};
      if (! any(strcmp(extension,{'png','svg','pdf'})))
        error('OrbitLab:InvalidFormat','Unknown figure format: %s',extension);
      endif
      print(figure_handle,fullfile(directory,[specification.id,'.',extension]),['-d',extension],'-r100');
    endfor
  endfor
endfunction

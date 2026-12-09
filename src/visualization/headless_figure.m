function [figure_handle, restore_toolkit] = headless_figure()
  backend = 'gnuplot';
  if (! any(strcmp(available_graphics_toolkits(),backend)))
    error('OrbitLab:MissingGnuplot','Install gnuplot for headless figure export');
  endif
  previous = graphics_toolkit();
  restore_toolkit = onCleanup(@() graphics_toolkit(previous));
  figure_handle = figure('Visible','off','Position',[50,50,1024,640], ...
                         'PaperPosition',[0,0,10.24,6.40],'PaperSize',[10.24,6.40]);
  graphics_toolkit(backend);
  if (! strcmp(graphics_toolkit(figure_handle),backend)), graphics_toolkit(figure_handle,backend); endif
endfunction

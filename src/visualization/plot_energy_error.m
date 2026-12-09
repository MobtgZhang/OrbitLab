function axes_handle = plot_energy_error(result,theme_name)
  if (nargin<2), theme_name = 'light'; endif
  report = analyze_conservation(result);
  if (! isfield(report,'energy')), error('OrbitLab:UnavailableInvariant','This model has no energy series'); endif
  error_value = report.energy.relative;
  label = 'Relative energy change';
  if (isempty(error_value)), error_value = report.energy.absolute; label = 'Absolute energy change'; endif
  axes_handle = render_view(gcf(),line_view('energy','Energy diagnostic', ...
                            ['Elapsed time: ',result.metadata.system.units],label, ...
                            result.t,max(eps,error_value),{},'semilogy'),theme(theme_name));
endfunction

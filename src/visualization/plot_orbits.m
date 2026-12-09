function axes_handle = plot_orbits(result,theme_name)
  if (nargin<2), theme_name = 'light'; endif
  bodies = size(result.q,2);
  system = result.metadata.system;
  labels = arrayfun(@(index) sprintf('Body %d',index),1:bodies,'UniformOutput',false);
  if (isfield(system,'body_names') && numel(system.body_names)==bodies), labels = system.body_names; endif
  coordinates = cell(1,3);
  for component = 1:3
    coordinates{component} = num2cell(result.q(:,:,component),1);
  endfor
  specification = line_view('orbits',sprintf('%s | %s',system.name,system.frame), ...
                            sprintf('x [%s]',system.units),sprintf('y [%s]',system.units), ...
                            coordinates{1},coordinates{2},labels,'orbit3');
  specification.z = coordinates{3};
  handles = render_view(gcf(),specification,theme(theme_name));
  axes_handle = handles(1);
endfunction

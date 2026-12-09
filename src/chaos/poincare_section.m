function [section,result] = poincare_section(rhs, state, options, component, level, sense)
  options.events = @(time,state) coordinate_crossing(state,component,level,sense);
  result = propagate(rhs,state,options);
  section = struct('t',[result.events.time].','states',[result.events.state].');
endfunction

function [value, terminal, direction] = coordinate_crossing(state,component,level,sense)
  value = state(component)-level;
  terminal = false;
  direction = sense;
endfunction

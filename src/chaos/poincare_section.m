function [section,result] = poincare_section(rhs, state, options, component, level, sense)
  options = defaults(options,struct('events',[]));
  extra = options.events;
  options.events = @(time,state) coordinate_crossing(time,state,component,level,sense,extra);
  result = propagate(rhs,state,options);
  crossings = result.events([result.events.index]==1);
  section = struct('t',reshape([crossings.time],[],1), ...
                   'states',reshape([crossings.state],numel(state),[]).');
endfunction

function [value, terminal, direction] = coordinate_crossing(time,state,component,level,sense,extra)
  value = state(component)-level;
  terminal = false;
  direction = sense;
  if (! isempty(extra))
    [other_value,other_terminal,other_direction] = extra(time,state);
    value = [value;other_value(:)];
    terminal = [terminal;other_terminal(:)];
    direction = [direction;other_direction(:)];
  endif
endfunction

function [value, terminal, sense] = apsis_event(~, state)
  value = dot(state(1:3),state(4:6));
  terminal = false;
  sense = 1;
endfunction

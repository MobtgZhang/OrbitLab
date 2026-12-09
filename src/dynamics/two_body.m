function rate = two_body(~, state, gm)
  rate = [state(4:6); central_acceleration(state(1:3), gm)];
endfunction

function [next, calls, defect] = integration_step(method, rhs, accel, time, state, step)
  defect = [];
  switch method
    case {'symplectic_euler', 'verlet', 'leapfrog', 'yoshida4'}
      half = numel(state) / 2;
      position = state(1:half);
      velocity = state(half+1:end);
      switch method
        case 'symplectic_euler'
          velocity += step * accel(position);
          position += step * velocity;
          calls = 1;
        case 'leapfrog'
          position += (step/2) * velocity;
          velocity += step * accel(position);
          position += (step/2) * velocity;
          calls = 1;
        case 'verlet'
          [position, velocity] = verlet_step(accel, position, velocity, step);
          calls = 2;
        case 'yoshida4'
          weight = 1 / (2 - nthroot(2, 3));
          for substep = step * [weight, 1-2*weight, weight]
            [position, velocity] = verlet_step(accel, position, velocity, substep);
          endfor
          calls = 6;
      endswitch
      next = [position; velocity];
    case 'euler'
      next = state + step * rhs(time, state);
      calls = 1;
    case 'rk2'
      slope = rhs(time, state);
      next = state + step * rhs(time + step/2, state + (step/2)*slope);
      calls = 2;
    case 'rk4'
      first = rhs(time, state);
      second = rhs(time+step/2, state+(step/2)*first);
      third = rhs(time+step/2, state+(step/2)*second);
      fourth = rhs(time+step, state+step*third);
      next = state + (step/6)*(first + 2*second + 2*third + fourth);
      calls = 4;
    case 'rk45'
      [next, defect] = dormand_prince(rhs, time, state, step);
      calls = 7;
  endswitch
endfunction

function [position, velocity] = verlet_step(accel, position, velocity, step)
  velocity += (step/2) * accel(position);
  position += step * velocity;
  velocity += (step/2) * accel(position);
endfunction

function [next, defect] = dormand_prince(rhs, time, state, step)
  persistent nodes = [0, 1/5, 3/10, 4/5, 8/9, 1, 1];
  persistent weights = [35/384, 0, 500/1113, 125/192, -2187/6784, 11/84, 0].';
  persistent difference = weights - [5179/57600, 0, 7571/16695, 393/640, -92097/339200, 187/2100, 1/40].';
  persistent tableau = [0,0,0,0,0,0; 1/5,0,0,0,0,0; 3/40,9/40,0,0,0,0;
                        44/45,-56/15,32/9,0,0,0;
                        19372/6561,-25360/2187,64448/6561,-212/729,0,0;
                        9017/3168,-355/33,46732/5247,49/176,-5103/18656,0;
                        weights(1:6).'];
  stages = zeros(numel(state), 7);
  stages(:,1) = rhs(time, state);
  for stage = 2:7
    increment = stages(:,1:stage-1) * tableau(stage,1:stage-1).';
    stages(:,stage) = rhs(time + nodes(stage)*step, state + step*increment);
  endfor
  next = state + step*(stages*weights);
  defect = step*(stages*difference);
endfunction

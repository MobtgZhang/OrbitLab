function [cosine, sine] = stumpff(parameter)
  if (abs(parameter) < 1e-3)
    cosine = 1/2 + parameter*(-1/24 + parameter*(1/720 + parameter*(-1/40320 + parameter/3628800)));
    sine = 1/6 + parameter*(-1/120 + parameter*(1/5040 + parameter*(-1/362880 + parameter/39916800)));
  elseif (parameter > 0)
    phase = sqrt(parameter);
    cosine = 2*(sin(phase/2)/phase)^2;
    sine = (1-sin(phase)/phase)/parameter;
  else
    phase = sqrt(-parameter);
    cosine = 2*(sinh(phase/2)/phase)^2;
    sine = (sinh(phase)/phase-1)/(-parameter);
  endif
endfunction

function report = lyapunov_spectrum(variational_rhs, initial, duration, interval)
  validateattributes([duration,interval],{'numeric'},{'real','finite','positive'});
  initial = initial(:);
  dimension = numel(initial);
  vectors = eye(dimension);
  state = initial;
  count = ceil(duration/interval);
  times = (0:count).'*duration/count;
  totals = zeros(1,dimension);
  exponents = zeros(count,dimension);
  options = odeset('RelTol',1e-10,'AbsTol',1e-12);
  for index = 1:count
    [~, values] = ode45(variational_rhs,times(index:index+1),[state;vectors(:)],options);
    state = values(end,1:dimension).';
    [vectors,triangular] = qr(reshape(values(end,dimension+1:end),dimension,dimension));
    totals += log(abs(diag(triangular))).';
    exponents(index,:) = totals/times(index+1);
  endfor
  report = struct('t',times(2:end),'exponents',exponents);
endfunction

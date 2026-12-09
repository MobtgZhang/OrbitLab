function diagnostic = resonance_angle(t, phase)
  phase = phase(:);
  t = t(:);
  if (numel(t)<4 || numel(t)!=numel(phase) || any(diff(t)<=0))
    error('OrbitLab:InvalidSeries','Resonance diagnostics require four or more ordered samples');
  endif
  uniform_t = linspace(t(1),t(end),numel(t)).';
  continuous = unwrap(phase);
  span = range(continuous);
  duration = t(end)-t(1);
  drift = (continuous(end)-continuous(1))/duration;
  classification = 'undetermined';
  if (span < 1.6*pi), classification = 'bounded during run'; endif
  if (span > 4*pi && abs(drift)*duration > 2*pi), classification = 'circulating during run'; endif
  signal = interp1(t,continuous,uniform_t);
  signal = detrend(signal);
  window = 0.5-0.5*cos(2*pi*(0:numel(signal)-1).'/(numel(signal)-1));
  spectrum = abs(fft(window.*signal))/sum(window);
  indexes = (1:floor(numel(signal)/2)).';
  frequency = (indexes-1)/(numel(signal)*(uniform_t(2)-uniform_t(1)));
  diagnostic = struct('wrapped',mod(phase+pi,2*pi)-pi,'continuous',continuous,'span',span,'drift',drift, ...
                      'classification',classification,'frequency',frequency,'spectrum',spectrum(indexes));
endfunction

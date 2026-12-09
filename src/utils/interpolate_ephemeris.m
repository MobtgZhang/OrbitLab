function [position, velocity] = interpolate_ephemeris(data, dates)
  dates = dates(:);
  grid = data(:,1);
  if (any(! isfinite(dates)) || any(dates<grid(1) | dates>grid(end)))
    error('OrbitLab:EphemerisRange','Requested dates are outside the ephemeris table');
  endif
  if (rows(data)==1)
    position = repmat(data(1,2:4),numel(dates),1);
    velocity = repmat(data(1,5:7),numel(dates),1);
    return;
  endif
  first = lookup(grid, dates, 'lr');
  second = first+1;
  width = grid(second)-grid(first);
  interval = width*86400;
  fraction = (dates-grid(first))./width;
  p0 = data(first,2:4); p1 = data(second,2:4);
  v0 = data(first,5:7); v1 = data(second,5:7);
  position = (1-fraction).^2.*((1+2*fraction).*p0+fraction.*interval.*v0) + ...
             fraction.^2.*((3-2*fraction).*p1+(fraction-1).*interval.*v1);
  velocity = 6*fraction.*(1-fraction).*(p1-p0)./interval + ...
             (1-4*fraction+3*fraction.^2).*v0 + (3*fraction.^2-2*fraction).*v1;
endfunction

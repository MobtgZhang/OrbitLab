function motion = motion_view(t, tracks, labels, frame, units, time_unit)
  if (! iscell(tracks)), tracks = {tracks}; endif
  if (nargin<6), time_unit = 'TU'; endif
  motion = struct('t',t(:),'tracks',{tracks},'labels',{labels},'frame',frame,'units',units,'time_unit',time_unit);
endfunction

function [data, metrics, views, motion] = lab_transfer(config)
  constants = orbit_constants();
  gm = constants.gm_earth;
  first = config.start_radius;
  second = config.finish_radius;
  transfer = hohmann(first,second,gm);
  t = linspace(0,transfer.time,250).';
  trajectory = kepler_universal([first,0,0],transfer.initial_velocity,t,gm);
  direction = linspace(0,2*pi,250).';
  circle = [cos(direction),sin(direction)];
  ratios = linspace(1,28,120).';
  dv = zeros(numel(ratios),2);
  times = dv;
  for index = 1:numel(ratios)
    target = first*ratios(index);
    h = hohmann(first,target,gm);
    b = bi_elliptic(first,target,35*first,gm);
    dv(index,:) = [h.delta_v,b.delta_v];
    times(index,:) = [h.time,b.time]/3600;
  endfor
  start = [first,0,0];
  finish = second*[0.25,sqrt(1-0.25^2),0];
  durations = transfer.time*[0.65,1,1.45,2.1];
  family = cell(size(durations));
  verification = zeros(size(durations));
  for index = 1:numel(durations)
    family{index} = lambert_solver(start,finish,durations(index),gm);
    verification(index) = family{index}.endpoint_error;
  endfor
  tracks = arrayfun(@(index) kepler_universal(start,family{index}.initial_velocity, ...
                    linspace(0,durations(index),240),gm),1:numel(durations),'UniformOutput',false);
  legends = arrayfun(@(duration) sprintf('%.2f h',duration/3600),durations,'UniformOutput',false);
  make_x = @(arcs) cellfun(@(arc) arc(:,1)/1000,arcs,'UniformOutput',false);
  make_y = @(arcs) cellfun(@(arc) arc(:,2)/1000,arcs,'UniformOutput',false);
  geometry = {first*circle,second*circle,trajectory};
  views = {line_view('hohmann','Earth-centered Hohmann transfer','x [1000 km]','y [1000 km]', ...
                     make_x(geometry),make_y(geometry),{'Initial circle','Target circle','Transfer'},'orbit'), ...
           line_view('budget','Coplanar circular transfers: impulse cost','Target-to-initial radius ratio','Total delta-v [km/s]', ...
                     ratios,dv,{'Hohmann','Bi-elliptic, rb/r1=35'}), ...
           line_view('time','Coplanar circular transfers: time cost','Target-to-initial radius ratio','Transfer time [h]', ...
                     ratios,times,{'Hohmann','Bi-elliptic, rb/r1=35'},'semilogy'), ...
           line_view('lambert','Zero-revolution Lambert family in Earth inertial plane','x [1000 km]','y [1000 km]', ...
                     make_x(tracks),make_y(tracks),legends,'orbit')};
  metrics = struct('hohmann_delta_v_km_s',transfer.delta_v,'hohmann_time_s',transfer.time, ...
                   'hohmann_terminal_position_error_km',norm(trajectory(end,:)+[second,0,0]), ...
                   'lambert_max_relative_residual',max(verification), ...
                   'plane_change_28_deg_km_s',plane_change(sqrt(gm/second),sqrt(gm/second),28*pi/180), ...
                   'mass_ratio_isp_300s',mass_ratio_for_burn(1000*transfer.delta_v,300));
  data = struct('transfer',transfer,'trajectory',trajectory,'t',t,'ratios',ratios,'delta_v',dv, ...
                'time_hours',times,'lambert',{family},'lambert_tracks',{tracks});
  motion = motion_view(t/3600,{trajectory/1000,repmat([0,0,0],numel(t),1)}, ...
                       {'Transfer','Earth center'},'Earth-centered inertial','1000 km','h');
endfunction

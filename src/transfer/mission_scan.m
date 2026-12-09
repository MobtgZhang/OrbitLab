function scan = mission_scan(earth, mars, departures, flight_days, constants)
  departures = departures(:).';
  flight_days = flight_days(:);
  if (any(flight_days <= 0)), error('OrbitLab:InvalidTransfer','Flight times must be positive'); endif
  [dates,durations] = meshgrid(departures,flight_days);
  arrivals = dates+durations;
  [earth_pos,earth_vel] = interpolate_ephemeris(earth,dates(:));
  [mars_pos,mars_vel] = interpolate_ephemeris(mars,arrivals(:));
  shape = size(dates);
  c3 = NaN(shape); capture = c3; injection = c3; arrival_speed = c3; residual = c3;
  failure = cell(shape);
  earth_parking = constants.earth_radius_km+300;
  mars_parking = 3396.19+300;
  for index = 1:numel(dates)
    try
      leg = lambert_solver(earth_pos(index,:),mars_pos(index,:),durations(index)*86400, ...
                           constants.gm_sun,struct('direction','prograde'));
    catch err
      if (! any(strcmp(err.identifier,{'OrbitLab:InfeasibleLambert','OrbitLab:DegenerateLambert','OrbitLab:LambertResidual'})))
        rethrow(err);
      endif
      failure{index} = err.identifier;
      continue;
    end_try_catch
    c3(index) = sum((leg.initial_velocity-earth_vel(index,:)).^2);
    arrival_speed(index) = norm(leg.final_velocity-mars_vel(index,:));
    injection(index) = sqrt(c3(index)+2*constants.gm_earth/earth_parking) - sqrt(constants.gm_earth/earth_parking);
    capture(index) = sqrt(arrival_speed(index)^2+2*constants.gm_mars/mars_parking) - sqrt(constants.gm_mars/mars_parking);
    residual(index) = leg.endpoint_error;
  endfor
  budget = injection+capture;
  front = reshape(pareto_front([budget(:),durations(:)]),shape);
  [best, index] = min(budget(:));
  if (! isfinite(best)), error('OrbitLab:NoMissionSolutions','All Lambert legs failed'); endif
  leg = lambert_solver(earth_pos(index,:),mars_pos(index,:),durations(index)*86400, ...
                       constants.gm_sun,struct('direction','prograde'));
  time = linspace(0,durations(index)*86400,280);
  trajectory = kepler_universal(earth_pos(index,:),leg.initial_velocity,time,constants.gm_sun);
  scan = struct('departures',departures,'flight_days',flight_days,'arrivals',arrivals,'c3',c3, ...
                'arrival_speed',arrival_speed,'injection',injection,'capture',capture,'budget',budget, ...
                'endpoint_error',residual,'pareto',front,'best_index',index,'best_departure',dates(index), ...
                'best_arrival',arrivals(index),'trajectory',trajectory,'trajectory_t',time(:),'failures',{failure});
endfunction

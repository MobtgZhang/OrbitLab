function system = scenario_solar_system(mode)
  if (nargin == 0), mode = 'ephemeris'; endif
  constants = orbit_constants();
  gm = [constants.gm_sun;22031.86855;324858.592;constants.gm_earth;constants.gm_moon; ...
        constants.gm_mars;126712764.1;37940584.8418;5794556.4;6836527.1];
  names = {'sun','mercury','venus','earth','moon','mars','jupiter_barycenter','saturn_barycenter', ...
           'uranus_barycenter','neptune_barycenter'};
  position = zeros(10,3);
  velocity = position;
  epoch = [];
  time_scale = 'model_time';
  source = 'Coplanar circular orbital approximation';
  if (strcmp(mode,'ephemeris'))
    for index = 2:numel(names)
      data = read_ephemeris(fullfile(orbitlab_root(),'data','ephemerides',[names{index},'.csv']));
      epoch = data(1,1);
      position(index,:) = data(1,2:4);
      velocity(index,:) = data(1,5:7);
    endfor
    time_scale = 'TDB';
    source = 'NASA/JPL DE421, data/ephemerides/de421.json';
  elseif (strcmp(mode,'circular'))
    radii = constants.au_km*[0,0.387,0.723,1,1,1.524,5.203,9.537,19.191,30.069];
    phase = [0,0.7,1.2,0.5,0.5,2.1,2.7,3.4,4.1,4.8];
    position(2:end,1:2) = (radii(2:end).*exp(1i*phase(2:end))).' * [1,-1i];
    position = real(position);
    speeds = sqrt(constants.gm_sun./radii(2:end));
    velocity(2:end,1:2) = real((1i*speeds.*exp(1i*phase(2:end))).' * [1,-1i]);
    position(5,:) += [384400,0,0];
    velocity(5,:) += [0,sqrt(constants.gm_earth/384400),0];
  else
    error('OrbitLab:UnknownScenario','Unknown solar system mode: %s',mode);
  endif
  position -= gm.'*position/sum(gm);
  velocity -= gm.'*velocity/sum(gm);
  system = struct('name','Solar system with Moon','model','nbody','masses',gm/constants.gm_sun, ...
                  'positions',position/constants.au_km,'velocities',velocity*constants.julian_year_s/constants.au_km, ...
                  'G',constants.gm_sun*constants.julian_year_s^2/constants.au_km^3, ...
                  'body_names',{names},'units','AU, Julian year, solar mass','frame','barycentric Ecliptic J2000', ...
                  'epoch',epoch,'time_scale',time_scale,'source',source);
endfunction

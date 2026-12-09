function [data, metrics, views, motion] = lab_kepler(config)
  cases = [0,0.6,1,1.5];
  labels = {'Circular','Elliptic, e=0.6','Parabolic','Hyperbolic, e=1.5'};
  position = cell(1,4);
  area = cell(1,4);
  times = linspace(-5,5,151).';
  for index = 1:4
    system = scenario_twobody(cases(index));
    [position{index}, velocity] = kepler_universal(system.positions,system.velocities,times,1);
    angular = cross(position{index},velocity,2);
    area{index} = angular(:,3)/2;
  endfor
  circ = simulate(scenario_twobody(),struct('integrator','verlet','t_end',config.periods*2*pi,'dt',config.dt));
  conservation = analyze_conservation(circ);
  exact = [cos(circ.t),sin(circ.t),zeros(size(circ.t))];
  error_value = sqrt(sum((circ.y(:,1:3)-exact).^2,2));
  means = linspace(-pi,pi,81);
  eccentricities = [linspace(0,0.95,40),0.99,0.9999];
  residual = zeros(numel(eccentricities),numel(means));
  for row = 1:numel(eccentricities)
    [~,residual(row,:)] = kepler_solver(means,eccentricities(row));
  endfor
  semimajor = linspace(0.5,4,30).';
  periods = 2*pi*semimajor.^(3/2);
  measured = zeros(size(periods));
  for index = 1:numel(periods)
    initial = [semimajor(index),0,0];
    v = [0,sqrt(1/semimajor(index)),0];
    quarter = kepler_universal(initial,v,periods(index)/4,1);
    measured(index) = norm(quarter/semimajor(index)-[0,1,0]);
  endfor
  inclined = struct('a',2,'e',0.55,'i',0.7,'raan',0.55,'argp',0.8,'nu',0);
  [start,speed] = elements_to_state(inclined,1);
  tilted = kepler_universal(start,speed,linspace(0,2*pi*sqrt(inclined.a^3),300),1);
  x = cellfun(@(values) values(:,1),position,'UniformOutput',false);
  y = cellfun(@(values) values(:,2),position,'UniformOutput',false);
  views = {line_view('conics','Kepler conics in central inertial plane','x [DU]','y [DU]',x,y,labels,'orbit'), ...
           line_view('areas','Kepler second law: instantaneous areal velocity','Model time [TU]','dA/dt [DU^2/TU]',times,area,labels), ...
           line_view('inclination','Inclined eccentric orbit and equatorial projection','x [DU]','y [DU]', ...
                     {tilted(:,1),tilted(:,1)},{tilted(:,2),tilted(:,2)},{'Orbit','Projection'},'orbit3'), ...
           map_view('roots','Elliptic Kepler equation: root residual','Mean anomaly [rad]','Eccentricity', ...
                    means,eccentricities,log10(max(abs(residual),eps)),'log10 |equation residual|','contour'), ...
           line_view('third_law','Kepler third law: period scaling','a [DU]','T [TU]',semimajor,periods,{},'loglog'), ...
           line_view('verlet_errors','Circular orbit: Verlet vs exact ephemeris','Time [orbital periods]','Error [normalized]', ...
                     circ.t/(2*pi),max(eps,[conservation.energy.relative,conservation.angular_momentum.relative,error_value]), ...
                     {'Energy (relative)','Angular momentum (relative)','Position [DU]'},'semilogy')};
  views{3}.z = {tilted(:,3),zeros(rows(tilted),1)};
  metrics = struct('max_kepler_residual',max(abs(residual(:))),'third_law_quarter_error',max(measured), ...
                   'max_relative_energy_error',max(conservation.energy.relative),'end_position_error',error_value(end));
  data = struct('circle',circ,'position',{position},'time',times,'residual',residual, ...
                'tilted',tilted,'verlet_metrics',[circ.t,circ.y(:,1:2),circ.y(:,4:5), ...
                 conservation.energy.relative,conservation.angular_momentum.relative,error_value]);
  views{7} = line_view('verlet_orbit','Circular orbit: 20-period Verlet demonstration','x [DU]','y [DU]', ...
                       num2cell([circ.y(:,1),exact(:,1)],1),[circ.y(:,2),exact(:,2)],{'Verlet','Exact'},'orbit');
  motion = motion_view(times,position,labels,'Central inertial','DU');
endfunction

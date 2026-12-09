function [geometry, views] = kepler_geometry(config)
  validateattributes(config.area_eccentricity,{'numeric'},{'scalar','real','finite','>=',0,'<=',0.95});
  validateattributes(config.sector_count,{'numeric'},{'scalar','integer','>=',4,'<=',24});
  eccentricities = [0,0.6,1,1.5];
  labels = {'Circle (e = 0)','Ellipse (e = 0.6)','Parabola (e = 1)','Hyperbola (e = 1.5)'};
  times = linspace(-5,5,151).';
  positions = cell(size(eccentricities));
  conic_x = positions;
  conic_y = positions;
  areal_rates = zeros(numel(times),numel(eccentricities));
  velocity_x = positions;
  velocity_y = positions;
  for index = 1:numel(eccentricities)
    e = eccentricities(index);
    system = scenario_twobody(e);
    [positions{index},velocity] = kepler_universal(system.positions,system.velocities,times,1);
    momentum = cross(positions{index},velocity,2);
    areal_rates(:,index) = momentum(:,3)/2;
    p = 1+e;
    catalog(index) = state_to_elements(system.positions,system.velocities,1);
    limit = pi;
    if (e >= 1), limit = acos((p/6-1)/e); endif
    anomaly = linspace(-limit,limit,401);
    radius = p./(1+e*cos(anomaly));
    conic_x{index} = radius.*cos(anomaly);
    conic_y{index} = radius.*sin(anomaly);
    velocity_limit = pi;
    if (e > 1), velocity_limit = acos(-1/e); endif
    velocity_anomaly = linspace(-velocity_limit,velocity_limit,401);
    velocity_x{index} = -sin(velocity_anomaly);
    velocity_y{index} = e+cos(velocity_anomaly);
  endfor
  hyperbolic_center = -catalog(end).a*catalog(end).e;
  asymptote_x = [-2,1.5];
  asymptote_y = sqrt(eccentricities(end)^2-1)*(asymptote_x-hyperbolic_center);
  conics = line_view('conics','Four conics at a shared periapsis','Transverse distance [DU]', ...
                    'Distance along apsis line [DU]',[conic_y,{[asymptote_y,NaN,-asymptote_y],0,0}], ...
                    [cellfun(@uminus,conic_x,'UniformOutput',false),{[-asymptote_x,NaN,-asymptote_x],0,-1}], ...
                    {},'orbit');
  conics.reference_series = 5;
  conics.series_style = { {'LineWidth',2.6},{'LineWidth',2.6},{'LineWidth',2.6},{'LineWidth',2.6}, ...
                          {'LineWidth',1.2},marker_style('o'),marker_style('d') };
  conics.annotations = struct('label',{labels{:},'Asymptote','Focus','Periapsis'}, ...
                              'series',num2cell(1:7), ...
                              'position',{[0,1.25],[0,3.18],[-4.84,4.38],[5.25,2.95], ...
                                          [5.18,-1.0],[0,-0.35],[0,-1.45]});
  conics.x_limits = [-6.45,6.45];
  conics.y_limits = [-1.85,5.05];

  hodograph = line_view('hodograph','Kepler velocity hodographs', ...
                       'v_x / √(GM/p)','v_y / √(GM/p)', ...
                       [velocity_x,{[0,0,0,0]}],[velocity_y,{eccentricities}],{},'orbit');
  hodograph.reference_series = 5;
  hodograph.series_style = { {'LineWidth',2.6},{'LineWidth',2.6},{'LineWidth',2.6},{'LineWidth',2.6},marker_style('o') };
  hodograph.annotations = struct('label',{labels{:}},'series',num2cell(1:4), ...
                                 'position',{[-1.42,-0.38],[1.42,0.27],[-1.49,1.35],[1.55,2.02]});
  hodograph.x_limits = [-2.1,2.1];
  hodograph.y_limits = [-1.15,2.69];

  [sectors, area_view, area_comparison] = area_study(config.area_eccentricity,config.sector_count);
  [orientation, element_view] = element_study();
  conversions = conversion_study();
  geometry = struct('positions',{positions},'times',times,'labels',{labels},'sectors',sectors, ...
                    'orientation',orientation,'conversions',conversions,'conic_elements',catalog, ...
                    'areal_rates',areal_rates,'expected_areal_rates',sqrt(1+eccentricities)/2, ...
                    'hodograph_centers',[zeros(numel(eccentricities),1),eccentricities.']);
  views = {area_view,area_comparison,conics,element_view,hodograph};
endfunction

function study = conversion_study()
  eccentricities = [0,0,0,0.62,0.62,0.999999,1,1.5].';
  inclinations = [0,0.72,pi,0,pi,0.72,0.72,0.72].';
  position_error = zeros(size(eccentricities));
  velocity_error = position_error;
  for index = 1:numel(eccentricities)
    input = struct('p',1.7,'e',eccentricities(index),'i',inclinations(index), ...
                   'raan',0.86,'argp',0.95,'nu',0.3);
    [position,velocity] = elements_to_state(input,1);
    recovered = state_to_elements(position,velocity,1);
    [rebuilt_position,rebuilt_velocity] = elements_to_state(recovered,1);
    position_error(index) = norm(rebuilt_position-position);
    velocity_error(index) = norm(rebuilt_velocity-velocity);
  endfor
  study = struct('eccentricity',eccentricities,'inclination',inclinations, ...
                 'position_error',position_error,'velocity_error',velocity_error);
endfunction

function [study, sectors, comparison] = area_study(e,count)
  a = 1/(1-e);
  semiminor = a*sqrt(1-e^2);
  mean_edges = linspace(0,2*pi,count+1).';
  [eccentric_edges,~] = kepler_solver(mean_edges,e);
  true_edges = mean_edges;
  eccentric_uniform_true = mod(atan2(sqrt(1-e^2)*sin(true_edges),e+cos(true_edges)),2*pi);
  eccentric_uniform_true(end) = 2*pi;
  equal_angle_areas = a*semiminor/2*diff(eccentric_uniform_true-e*sin(eccentric_uniform_true));
  expected = pi*a*semiminor/count;
  polygon = zeros(count,1);
  for index = 1:count
    eccentric = linspace(eccentric_edges(index),eccentric_edges(index+1),128).';
    polygon(index) = polyarea([0;a*(cos(eccentric)-e)],[0;semiminor*sin(eccentric)]);
  endfor
  edges = [a*(cos(eccentric_edges)-e),semiminor*sin(eccentric_edges)];
  [windows,sectors] = apsis_windows(a,semiminor,e,count,expected);
  comparison = line_view('area_comparison','Sector area under two sampling rules','Sector index', ...
                         'Area / mean area',(1:count).',[polygon,equal_angle_areas]/expected, ...
                         {'Equal elapsed time (polygon)','Equal true angle (exact)'});
  comparison.series_style = { {'Marker','o'},{'Marker','s'} };
  comparison.x_limits = [0.75,count+0.25];
  study = struct('eccentricity',e,'times',mean_edges*a^(3/2),'period',2*pi*a^(3/2), ...
                 'expected_area',expected,'vertices',edges,'polygon_areas',polygon, ...
                 'equal_angle_areas',equal_angle_areas,'apsis_windows',windows,'analytic_areas', ...
                 a*semiminor/2*diff(eccentric_edges-e*sin(eccentric_edges)));
endfunction

function [windows, specification] = apsis_windows(a,b,e,count,area)
  mean_bounds = [-pi/count,pi/count;pi-pi/count,pi+pi/count];
  eccentric_bounds = kepler_solver(mean_bounds,e);
  apsis_x = [a*(1-e),-a*(1+e)];
  radius = abs(apsis_x);
  speed = sqrt(2./radius-1/a);
  elapsed = 2*pi*a^(3/2)/count;
  constants = orbit_constants();
  distance_unit = 7000;
  time_unit = sqrt(distance_unit^3/constants.gm_earth);
  velocity_unit = distance_unit/time_unit;
  eccentric = linspace(0,2*pi,401);
  x = {a*(cos(eccentric)-e)};
  y = {b*sin(eccentric)};
  angular_span = zeros(2,1);
  for index = 1:2
    window = linspace(eccentric_bounds(index,1),eccentric_bounds(index,2),129);
    arc_x = a*(cos(window)-e);
    arc_y = b*sin(window);
    fills(index) = struct('x',distance_unit*[0,arc_x]/1000, ...
                          'y',distance_unit*[0,arc_y]/1000,'color_index',index+1);
    tip = (-1)^(index+1)*0.68*b*speed(index)/speed(1);
    arrow_head = tip-0.12*tip;
    wing = 0.055*abs(tip);
    x{index+1} = [0,arc_x,0,NaN,apsis_x(index)*ones(1,2),NaN, ...
                  apsis_x(index)+[-wing,0,wing]];
    y{index+1} = [0,arc_y,0,NaN,0,tip,NaN,arrow_head,tip,arrow_head];
    angular_span(index) = diff(unwrap(atan2(arc_y,arc_x))([1,end]));
  endfor
  earth = constants.earth_radius_km/distance_unit;
  x = [x,{0,earth*cos(eccentric)}];
  y = [y,{0,earth*sin(eccentric)}];
  scale = @(coordinates) cellfun(@(points) distance_unit*points/1000,coordinates,'UniformOutput',false);
  specification = line_view('areas','Equal time, equal area around Earth','x [1,000 km]','y [1,000 km]', ...
                            scale(x),scale(y),{},'orbit');
  specification.fills = fills;
  specification.series_style = {{'LineWidth',2.4},{'LineWidth',3},{'LineWidth',3}, ...
                                marker_style('o'),{'LineStyle',':','LineWidth',1.8}};
  specification.reference_series = [4,5];
  specification.x_limits = distance_unit*a*([-1.15,1.15]-e)/1000;
  specification.y_limits = distance_unit*[-1.27*b,1.29*b]/1000;
  apogee_label = -a*e-0.65*a;
  perigee_label = -a*e+0.65*a;
  specification.annotations = struct( ...
    'label',{sprintf('Each sector  %.1f min  ·  %.3g million km²',elapsed*time_unit/60,area*distance_unit^2/1e6), ...
             sprintf('Apogee  %.3g°  ·  %.2f km/s',angular_span(2)*180/pi,speed(2)*velocity_unit), ...
             sprintf('Perigee  %.3g°  ·  %.2f km/s',angular_span(1)*180/pi,speed(1)*velocity_unit),'Earth'}, ...
    'series',{4,3,2,4}, ...
    'position',scale({[-a*e,1.15*b],[apogee_label,-1.11*b],[perigee_label,-1.11*b],[0,0.15*b]}));
  windows = struct('mean_bounds',mean_bounds,'eccentric_bounds',eccentric_bounds,'radius',radius, ...
                   'speed',speed,'elapsed',elapsed,'angular_span',angular_span, ...
                   'area',a*b/2*diff(eccentric_bounds-e*sin(eccentric_bounds),1,2), ...
                   'distance_unit_km',distance_unit,'time_unit_s',time_unit);
endfunction

function [study, specification] = element_study()
  elements = struct('a',2,'e',0.55,'i',pi/4,'raan',pi/3,'argp',pi/4,'nu',0);
  [start,speed] = elements_to_state(elements,1);
  elapsed = linspace(0,2*pi*elements.a^(3/2),361).';
  tilted = kepler_universal(start,speed,elapsed,1);
  unit_node = [cos(elements.raan),sin(elements.raan),0];
  side = [-unit_node(2),unit_node(1),0];
  tilted_side = cos(elements.i)*side+[0,0,sin(elements.i)];
  zero = [0,0,0];
  ascending = elements;
  ascending.nu = -elements.argp;
  node = elements_to_state(ascending,1);
  descending = ascending;
  descending.nu += pi;
  far_node = elements_to_state(descending,1);
  sample = elements;
  sample.nu = pi/2;
  sample_position = elements_to_state(sample,1);
  azimuth = atan2d(unit_node(2),unit_node(1));
  equator = [-3,-1.95;2.55,-1.95;2.55,2.05;-3,2.05];
  plane = [-2.95,-3;2.05,-3;2.05,1.65;-2.95,1.65];
  reference_plane = equator(:,1)*unit_node+equator(:,2)*side;
  orbit_plane = plane(:,1)*unit_node+plane(:,2)*tilted_side;
  above = orbit_arc(elements,unit_node,tilted_side,0,pi);
  below = orbit_arc(elements,unit_node,tilted_side,pi,2*pi);
  raan = angle_arc([1,0,0],[0,1,0],0,elements.raan,1.62);
  normal = cross(unit_node,tilted_side);
  main = spatial_panel('Orbit and reference planes', ...
      {plane_grid(equator,unit_node,side),plane_grid(plane,unit_node,tilted_side), ...
       [reference_plane;reference_plane(1,:)],[orbit_plane;orbit_plane(1,:)], ...
       [zero;2.5,0,0;NaN(1,3);zero;0,0,1.55],[-2.95*unit_node;2.56*unit_node], ...
       below,above,raan,[sample_position.*[1,1,0];sample_position], ...
       [zero;1.55*normal],node,far_node,start,sample_position,zero}, ...
      [4,1,4,1,4,3,1,1,2,5,1,3,3,7,5,2], ...
      {{':',0.65},{':',0.65},{'-',1},{'-',1},{'--',1.2},{'-',1.6},{'--',2.2},{'-',3.0}, ...
       {'-',1.7},{':',1.3},{'-',1.3},'o','o','o','o','o'});
  main.fills = struct('x',{reference_plane(:,1),orbit_plane(:,1)}, ...
                      'y',{reference_plane(:,2),orbit_plane(:,2)}, ...
                      'z',{reference_plane(:,3),orbit_plane(:,3)},'color_index',{4,1},'strength',{0.1,0.13});
  main.orthographic_view = [azimuth+49,22];
  main.annotations = struct('label',{'Reference plane','Orbital plane','Ascending node','Descending node','Ω','x','z','h'}, ...
      'series',{3,4,12,13,9,5,5,11}, ...
      'position',{-1.75*unit_node-2.38*side,1.04*unit_node-3.25*tilted_side, ...
                  node+0.29*unit_node+0.41*tilted_side,far_node-0.50*unit_node+0.47*tilted_side, ...
                  1.74*[cos(elements.raan/2),sin(elements.raan/2),0]-0.27*side, ...
                  [2.66,0,0],[0,0,1.72],1.73*normal});

  east = [1,0,0]; north = [0,1,0];
  inc_ray = 1.35*[cos(elements.i),sin(elements.i),0];
  hinge = spatial_panel('Section across the node line', ...
      {[-1.25*east;1.35*east],[-inc_ray;inc_ray],angle_arc(east,north,0,elements.i,0.83),zero}, ...
      [4,1,5,3],{{'-',1.9},{'-',2.5},{'-',1.8},'o'});
  hinge.kind = 'orbit';
  hinge.fills = struct('x',[0,1.35,inc_ray(1)],'y',[0,0,inc_ray(2)],'color_index',5,'strength',0.12);
  hinge.annotations = struct('label',{'Reference plane','Orbital plane','i = 45°'},'series',{1,2,3}, ...
      'position',{[0.84,-0.19],[-0.55,-0.79],[0.54,0.27]});
  hinge.x_limits = [-1.38,1.52];
  hinge.y_limits = [-1.03,1.13];

  basis = [unit_node;tilted_side].';
  local_orbit = [tilted*basis,zeros(rows(tilted),1)];
  local_periapsis = [start*basis,0];
  local_sample = [sample_position*basis,0];
  apsis_angle = elements.argp;
  orbit_face = spatial_panel('Along the orbital normal', ...
      {local_orbit,[zero;1.54*east],[zero;local_periapsis],[zero;local_sample], ...
       angle_arc(east,north,0,apsis_angle,0.52),angle_arc(east,north,apsis_angle,apsis_angle+sample.nu,0.82), ...
       zero,local_periapsis,local_sample}, ...
      [1,3,7,5,7,5,2,7,5],{{'-',2.25},{'-',1.2},{'-',1.2},{'-',1.2},{'-',1.65},{'-',1.65},'o','o','o'});
  orbit_face.kind = 'orbit';
  orbit_face.annotations = struct('label',{'ω','ν','Periapsis','Position','Node direction'},'series',{5,6,8,9,2}, ...
      'position',{[0.58,0.22],[0.01,0.63],[0.94,0.85],[-1.18,1.18],[1.16,-0.20]});
  orbit_face.x_limits = [-3.22,1.92];
  orbit_face.y_limits = [-3.05,1.37];
  specification = struct('id','inclination','panels',{{main,hinge,orbit_face}}, ...
                        'panel_positions',[0.025,0.10,0.63,0.82;0.68,0.56,0.29,0.36;0.68,0.045,0.29,0.47]);
  study = struct('elements',elements,'position',tilted,'ascending_node',node,'periapsis',start, ...
                 'descending_node',far_node,'sample_true_anomaly',sample.nu,'sample_position',sample_position, ...
                 'ascending_direction',unit_node,'orbital_normal',normal);
endfunction

function points = orbit_arc(elements,east,north,start_angle,end_angle)
  angle = linspace(start_angle,end_angle,181).';
  radius = elements.a*(1-elements.e^2)./(1+elements.e*cos(angle-elements.argp));
  points = radius.*(cos(angle)*east+sin(angle)*north);
endfunction

function points = plane_grid(bounds,east,north)
  points = zeros(0,3);
  for across = ceil(min(bounds(:,1))):floor(max(bounds(:,1)))
    points = [points; across*east+min(bounds(:,2))*north;across*east+max(bounds(:,2))*north;NaN(1,3)];
  endfor
  for across = ceil(min(bounds(:,2))):floor(max(bounds(:,2)))
    points = [points; across*north+min(bounds(:,1))*east;across*north+max(bounds(:,1))*east;NaN(1,3)];
  endfor
endfunction

function points = angle_arc(east,north,start_angle,end_angle,radius)
  angle = linspace(start_angle,end_angle,51).';
  points = radius*(cos(angle)*east+sin(angle)*north);
  radial = cos(end_angle)*east+sin(end_angle)*north;
  tangent = -sin(end_angle)*east+cos(end_angle)*north;
  head = points(end,:)-0.13*radius*tangent;
  points = [points;NaN(1,3);head+0.07*radius*radial;points(end,:);head-0.07*radius*radial];
endfunction

function specification = spatial_panel(title_text,curves,colors,styles)
  x = cellfun(@(points) points(:,1),curves,'UniformOutput',false);
  y = cellfun(@(points) points(:,2),curves,'UniformOutput',false);
  specification = line_view('',title_text,'','',x,y,{},'orbit3');
  specification.z = cellfun(@(points) points(:,3),curves,'UniformOutput',false);
  specification.hide_frame = true;
  specification.font_size = 5.6;
  specification.title_size = 7;
  specification.annotation_size = 5.2;
  specification.color_indices = colors;
  specification.series_style = cell(size(styles));
  for index = 1:numel(styles)
    style = styles{index};
    if (iscell(style))
      specification.series_style{index} = {'LineStyle',style{1},'LineWidth',style{2}};
    else
      specification.series_style{index} = marker_style(style);
    endif
  endfor
endfunction

function style = marker_style(marker)
  style = {'LineStyle','none','Marker',marker,'MarkerSize',6,'MarkerFaceColor','auto'};
endfunction

function views = nbody_views(data)
  views = [binary_views(data.binary,data.binary_check),solar_views(data),encounter_views(data.scattering,data.encounter), ...
           cluster_views(data.cluster,data.cluster_check),force_views(data.benchmark)];
endfunction

function views = binary_views(run,study)
  one_period = run.t<=2*pi;
  left = reshape(run.q(one_period,1,:),[],3);
  right = reshape(run.q(one_period,2,:),[],3);
  center = study.center(one_period,:);
  markers = unique(round(linspace(1,rows(center),6)));
  spokes = segments(left(markers,:),right(markers,:));
  geometry = orbit_view('Stellar paths in the inertial frame','DU', ...
                        {spokes,left,right,center,left(markers,:),right(markers,:),center(markers,:)}, ...
                        {},[4,1,2,3,1,2,3]);
  geometry.orthographic_view = [0,72];
  geometry.projection_unit = 'DU';
  geometry.series_style = {{'LineWidth',1.35},{'LineWidth',3.5},{'LineWidth',3.5}, ...
                           {'LineWidth',2.7,'LineStyle','--'},mark('o',5.2),mark('s',4.8),mark('o',4.5)};
  geometry.series_strength = [0.59,1,1,0.92,1,1,1];
  geometry.hide_grid = true;
  geometry.annotations = [note(left(1,:)+[0.02,0,0],'Star A',2,'left','top'), ...
                          note(right(1,:)-[0.02,0,0],'Star B',3,'right','top'), ...
                          note(center(markers(3),:),'  Center of mass',4,'left','bottom')];
  centered = left-center;
  barycentric = orbit_view('Center-of-mass frame','DU', ...
                           {centered,[centered(1,:);right(1,:)-center(1,:)],centered(1,:), ...
                            right(1,:)-center(1,:),zeros(1,3)}, {},[4,4,1,2,3]);
  barycentric.orthographic_view = [0,45];
  barycentric.projection_unit = 'DU';
  barycentric.series_style = {{'LineWidth',2.8},{'LineStyle','--','LineWidth',1.6}, ...
                              mark('o',5),mark('s',5),mark('o',3)};
  barycentric.x_ticks = [-0.5,0,0.5];
  barycentric.y_ticks = barycentric.x_ticks;
  barycentric.hide_grid = true;
  barycentric.annotations = [note(centered(1,:)*1.13,'A',3,'center','bottom'), ...
                             note((right(1,:)-center(1,:))*1.13,'B',4,'center','bottom')];
  drift = line_view('','Uniform center-of-mass drift','Time / period','Displacement [DU]', ...
                    run.t/(2*pi),study.center-study.center(1,:),{});
  drift = label_ends(drift,{'x','y','z'});
  binary_orbit = panels('binary',{geometry,barycentric,drift}, ...
                         [0.07,0.13,0.53,0.77;0.70,0.61,0.25,0.30;0.70,0.13,0.25,0.28]);

  report = study.conservation;
  reference_error = 0.42*study.max_error(end)*(study.steps/study.steps(end)).^2;
  measured = line_view('','Verlet error against the circular solution','Verlet step [TU]','Peak position error [DU]', ...
                        study.steps,[study.max_error,reference_error],{},'loglog');
  measured.series_style = {{'Marker','o','LineWidth',2},{'LineStyle','--','LineWidth',1.4}};
  measured.annotations = [note([study.steps(2),study.max_error(2)*1.22],'Measured',1,'right','bottom'), ...
                          note([study.steps(2),reference_error(2)/1.2],'Slope 2',2,'left','top')];
  periods = run.t/(2*pi);
  residual = line_view('','Energy error over four periods','Time / period','Relative energy error',periods, ...
                       visible_log(report.energy.relative),{},'semilogy');
  residual.y_ticks = 10.^(-14:2:-8);
  momentum = line_view('','Momentum and center-of-mass residuals','Time / period','Normalized deviation',periods, ...
                       visible_log([report.angular_momentum.relative,report.linear_momentum.absolute, ...
                                    report.center_of_mass_error],1e-17),{},'semilogy');
  momentum.color_indices = [2,3,4];
  momentum.series_style = {{'LineWidth',1.2},{'LineWidth',1.2,'LineStyle','--'},{'LineWidth',1.2,'LineStyle',':'}};
  momentum.y_ticks = 10.^(-17:-14);
  residual.x_limits = [0,4];
  momentum.x_limits = residual.x_limits;
  residual.xlabel = '';
  conservation = panels('conservation',{measured,residual,momentum}, ...
                         [0.083,0.12,0.405,0.752;0.602,0.58,0.362,0.295;0.602,0.12,0.362,0.33]);
  conservation.canvas_aspect = 1.43;
  conservation.shared_key = make_key(momentum,{'Angular momentum','Linear momentum','Center of mass'});
  views = {binary_orbit,conservation};
endfunction

function views = solar_views(data)
  tracks = data.solar_tracks;
  inner = solar_map(tracks,[2,3,4,6],{'Mercury','Venus','Earth','Mars'},'Inner Solar System',[-25,45,155,-115]);
  circular = data.circular_reference.metadata.system.positions;
  radii = vecnorm(circular(7:10,:)-circular(1,:),2,2);
  outer = solar_map(tracks,7:10,{'Jupiter','Saturn','Uranus','Neptune'},'Giant planets and circular guides',[25,-54,51,-4],radii);
  solar = panels('solar',{inner,outer},[0.06,0.12,0.43,0.77;0.55,0.12,0.43,0.77]);

  reference = data.solar_check;
  labels = {'Earth','Mars'};
  days = cellfun(@after_epoch,reference.days,'UniformOutput',false);
  positive = @(values) visible_log(after_epoch(values));
  disagreement = line_view('','DE421 states and the Newtonian model','Elapsed time [day]','Heliocentric position residual [km]', ...
                           days,cellfun(positive,reference.residual_km,'UniformOutput',false),{},'semilogy');
  change = line_view('','Effect of tightening the integration','Elapsed time [day]','Change under refinement [km]', ...
                     days,cellfun(positive,reference.refinement_km,'UniformOutput',false),{},'semilogy');
  if (all(cellfun(@(values) all(isnan(values)),days)))
    disagreement.title = 'DE421 comparison requires a post-epoch sample';
    disagreement.y_limits = [1e-6,1];
    change.y_limits = [1e-8,1];
    disagreement.x_limits = [0,4];
    change.x_limits = [0,4];
  endif
  disagreement.series_style = repmat({{'Marker','o','MarkerSize',2.2}},1,numel(labels));
  change.series_style = disagreement.series_style;
  disagreement = label_ends(disagreement,labels,[1,1.22]);
  change = label_ends(change,labels);
  comparison = panels('ephemeris',{disagreement,change},[0.09,0.15,0.38,0.72;0.57,0.15,0.38,0.72]);

  moon = data.lunar_check;
  window = moon.time<=min(29/365.25,moon.time(end));
  lunar_track = moon.relative_km(window,:)/1000;
  lunar_samples = unique(round(linspace(1,rows(lunar_track),6)));
  lunar_rays = segments(zeros(numel(lunar_samples),3),lunar_track(lunar_samples,:));
  lunar_map = orbit_view('Earth-centered lunar motion','1000 km', ...
                         {lunar_rays,lunar_track,zeros(1,3),lunar_track(lunar_samples,:)}, {},[4,1,4,1]);
  lunar_map.orthographic_view = [28,66];
  lunar_map.projection_unit = '1000 km';
  lunar_map.series_style = {{'LineWidth',1.3},{'LineWidth',3.3},mark('o',7),mark('o',4)};
  lunar_map.series_strength = [0.52,1,1,1];
  lunar_map.hide_grid = true;
  lunar_map.annotations = [note([0,0,0],'  Earth',3,'left','top'), ...
                          note(1.07*lunar_track(1,:),'Epoch',2,'center','top')];
  radial = line_view('','Earth–Moon separation','Elapsed time [day]','Range [1000 km]', ...
                     {moon.time*365.25,moon.isolated_time*365.25}, ...
                     {vecnorm(moon.relative_km,2,2)/1000,vecnorm(moon.exact_km,2,2)/1000}, ...
                     {});
  radial.series_style = {{'LineWidth',2.3},{'LineStyle','--','LineWidth',1.4}};
  radial.xlabel = '';
  tolerance = line_view('','Solar perturbations and integration error','Elapsed time [day]','Vector difference [km]', ...
                         {after_epoch(moon.time)*365.25,after_epoch(moon.isolated_time)*365.25}, ...
                         {positive(moon.solar_difference_km),positive(moon.integration_error_km)}, ...
                         {},'semilogy');
  tolerance.series_style = radial.series_style;
  tolerance.y_ticks = 10.^(-12:3:6);
  lunar = panels('lunar',{lunar_map,radial,tolerance},[0.077,0.12,0.427,0.756;0.607,0.583,0.354,0.294;0.607,0.12,0.354,0.33]);
  lunar.canvas_aspect = 1.43;
  lunar.shared_key = make_key(radial,{'Full model','Isolated pair'});
  views = {solar,comparison,lunar};
endfunction

function panel = solar_map(tracks,bodies,labels,title_text,bearings,radii)
  centered = cellfun(@(body) body-tracks{1},tracks(bodies),'UniformOutput',false);
  endpoints = cellfun(@(body) body(end,:),centered,'UniformOutput',false);
  initial = cellfun(@(body) body(1,:),centered,'UniformOutput',false);
  count = numel(centered);
  extent = max(cellfun(@(body) max(vecnorm(body(:,1:2),2,2)),centered));
  guides = {};
  if (nargin==6)
    phase = linspace(0,2*pi,360).';
    for index = 1:count
      guides{index} = radii(index)*[cos(phase),sin(phase),zeros(size(phase))];
    endfor
    extent = max(extent,max(radii));
  endif
  positions = cell(1,count);
  leaders = cell(1,count);
  for index = 1:count
    body = centered{index};
    [~,sample] = max(body(:,1:2)*[cosd(bearings(index));sind(bearings(index))]./vecnorm(body(:,1:2),2,2));
    anchor = body(sample,:);
    outward = anchor/norm(anchor(1:2));
    positions{index} = anchor+0.055*extent*outward;
    leaders{index} = [anchor;positions{index}];
  endfor
  guide_count = numel(guides);
  panel = orbit_view(title_text,'AU',[guides,centered,initial,endpoints,leaders,{zeros(1,3)}], ...
                     {},[1:guide_count,1:count,1:count,1:count,1:count,7],false);
  panel.series_style = [repmat({{'LineStyle','--','LineWidth',1.6}},1,guide_count),repmat({{'LineWidth',3.4}},1,count), ...
                        repmat({{'LineStyle','none','Marker','o','MarkerSize',5}},1,count), ...
                        repmat({mark('s',4.3)},1,count),repmat({{'LineWidth',1}},1,count),{mark('o',6)}];
  panel.series_strength = [0.58*ones(1,guide_count),ones(1,3*count),0.80*ones(1,count),1];
  panel.annotations = note([0,0,0],'  Sun',guide_count+4*count+1,'left','top');
  for index = 1:count
    alignment = 'left';
    if (positions{index}(1)<0), alignment = 'right'; endif
    if (abs(positions{index}(1))>0.8*extent)
      panel.annotations(end+1) = note(positions{index},labels{index},guide_count+index,'center','bottom');
    else
      panel.annotations(end+1) = note(positions{index},labels{index},guide_count+index,alignment,'middle');
    endif
  endfor
  panel.x_limits = [-extent,extent]*1.14;
  panel.y_limits = panel.x_limits;
  panel.hide_grid = true;
endfunction

function views = encounter_views(run,study)
  track = arrayfun(@(body) reshape(run.q(:,body,:),[],3),1:3,'UniformOutput',false);
  pair = reshape(study.closest.state(1:9),3,3).';
  link = pair([study.closest.body,3],:);
  event_window = run.t<=study.closest.time+1.4;
  cropped = cellfun(@(values) values(event_window,:),track,'UniformOutput',false);
  path = orbit_view('Massless particle through a moving binary','DU', ...
                    [cropped,{track{3}(1,:),cropped{3}(end,:),pair(1,:),pair(2,:),pair(3,:),link}], ...
                    {},[4,3,2,2,2,4,3,2,5],false);
  path.series_style = {{'LineWidth',2},{'LineStyle','--','LineWidth',2.1},{'LineWidth',3.4}, ...
                       {'LineStyle','none','Marker','o','MarkerSize',5},mark('o',5),mark('o',4),mark('o',4),mark('o',4), ...
                       {'LineWidth',1.8}};
  path.annotations = [note(track{3}(1,:)+[0.12,0.06,0],'Launch',4,'left','bottom'), ...
                      note(pair(1,:)+[0.10,0,0],'A',6,'left','middle'), ...
                      note(pair(2,:)+[-0.08,-0.08,0],'B',7,'right','top'), ...
                      note(pair(3,:)+[-0.06,0.13,0],'Closest approach',9,'right','bottom')];
  path.x_limits = [min(cellfun(@min,path.x))-0.12,max(cellfun(@max,path.x))+0.24];
  path.hide_grid = true;
  window = abs(run.t-study.closest.time)<=0.10;
  primary_colors = [4,3];
  offset = link(2,:)-link(1,:);
  phase = linspace(0,2*pi,120).';
  disk = study.collision_radius*[cos(phase),sin(phase),zeros(size(phase))];
  relative = track{3}-track{study.closest.body};
  event_time = [run.t(window);study.closest.time];
  [~,order] = sort(event_time);
  relative = [relative(window,:);offset];
  relative = relative(order,:);
  velocity = reshape(study.closest.state(10:18),3,3).';
  tangent = velocity(3,:)-velocity(study.closest.body,:);
  tangent /= norm(tangent);
  outward = offset/norm(offset);
  angle_size = 0.18*norm(offset);
  corner = offset+angle_size*[tangent;tangent-outward;-outward];
  tangent_line = offset+norm(offset)*[-1.5;1.25]*tangent;
  near = orbit_view(sprintf('Closest approach to primary %s','AB'(study.closest.body)),'DU', ...
                    {tangent_line,relative,[zeros(1,3);offset],disk,zeros(1,3),offset,corner}, ...
                    {},[4,2,5,5,primary_colors(study.closest.body),2,4],false);
  near.series_style = {{'LineStyle','--','LineWidth',1.3},{'LineWidth',3.3},{'LineWidth',2.1}, ...
                       {'LineWidth',1},mark('o',4),mark('o',5),{'LineWidth',1.1}};
  near.series_strength = [0.65,1,1,0.72,1,1,0.8];
  near.fills = struct('x',disk(:,1),'y',disk(:,2),'color_index',5,'strength',0.17);
  near.annotations = [note(0.50*offset,sprintf('%.3f DU  ',study.closest.distance),3,'right','middle'), ...
                      note([-study.collision_radius,0,0],'Collision radius  ',4,'right','top')];
  scale = max(study.closest.distance,study.collision_radius);
  near.x_limits = 2.4*scale*[-1,1];
  near.y_limits = 1.75*scale*[-1,1];
  near.hide_grid = true;
  near.xlabel = '';
  near.ylabel = 'Relative y [DU]';
  range = line_view('','Distance to each primary','Time [TU]','Separation [DU]', ...
                     {run.t,run.t,[1;1]*study.closest.time,study.closest.time}, ...
                     {study.distances(:,1),study.distances(:,2),[0.06;15],study.closest.distance},{},'semilogy');
  range.color_indices = [4,3,5,5];
  range.series_style = {{},{'LineStyle','--'},{'LineStyle',':','LineWidth',1},mark('o',5)};
  range.series_strength = [1,1,0.64,1];
  range.annotations = [note([study.closest.time,0.075],sprintf('  t = %.2f TU',study.closest.time),4,'left','bottom'), ...
                       note([run.t(end),study.distances(end,1)*1.26],'A',1,'right','bottom'), ...
                       note([run.t(end),study.distances(end,2)/1.26],'B',2,'right','top')];
  trajectory = panels('scattering',{path,near,range},[0.07,0.13,0.49,0.76;0.67,0.59,0.28,0.31;0.67,0.13,0.28,0.31]);

  balance = line_view('','Inertial energy and angular momentum exchange','Time [TU]','Change in specific energy', ...
                       run.t,[study.energy-study.energy(1),study.angular_momentum-study.angular_momentum(1)], ...
                       {});
  balance.series_style = {{'LineWidth',3.1},{'LineStyle','--','LineWidth',2.2}};
  residual = line_view('','Rotating-frame integral','Time [TU]','|Change in rotating energy|', ...
                        run.t,visible_log(abs(study.rotating_error)),{},'semilogy');
  exchange = panels('exchange',{balance,residual},[0.09,0.15,0.50,0.68;0.68,0.15,0.27,0.68]);
  exchange.shared_key = make_key(balance,{'Energy change','Frequency × angular momentum change'});

  categories = arrayfun(@(code) find(study.outcome==code),[2,0,1],'UniformOutput',false);
  occupied = !cellfun(@isempty,categories);
  selected = cellfun(@(index) study.offset(index),categories,'UniformOutput',false);
  labels = {'Far and outbound','Other at horizon','Collision'};
  approach = line_view('','Closest approach across the launch line','Launch height [DU]','Minimum primary separation [DU]', ...
                        [{study.offset([1,end])}, selected(occupied)], ...
                        [{study.collision_radius*[1;1]},cellfun(@(index) study.minimum(index),categories(occupied),'UniformOutput',false)], ...
                        {},'semilogy');
  styles = {mark('o',4),mark('s',4),mark('x',5)};
  colors = [1,3,5];
  approach.series_style = [{{'LineStyle',':','LineWidth',1.3}},styles(occupied)];
  approach.color_indices = [5,colors(occupied)];
  approach.annotations = note([0,study.collision_radius*0.89],'Collision radius',1,'center','top');
  approach.y_limits = [0.65*study.collision_radius,1.35*max(study.minimum)];
  index = categories{1};
  angle = line_view('','Outgoing direction at the time horizon','Launch height [DU]','Velocity heading [deg]', ...
                     nonempty(study.offset(index)),nonempty(study.angle(index)),{});
  angle.series_style = {mark('o',4)};
  angle.x_limits = [study.offset(1),study.offset(end)];
  angle.y_limits = [-190,190];
  angle.y_ticks = -180:90:180;
  sweep = panels('impact_scan',{approach,angle},[0.09,0.15,0.38,0.68;0.57,0.15,0.38,0.68]);
  sweep.shared_key = make_key(approach,labels(occupied),2:numel(approach.x));
  views = {trajectory,exchange,sweep};
endfunction

function views = cluster_views(run,study)
  index = study.snapshots;
  cloud = run.q(index,:,:)-reshape(run.invariants.center_of_mass(index,:),[],1,3);
  extent = 1.05*max(abs(cloud(:)));
  snapshots = cell(1,numel(index));
  roles = {'Initial','Peak compression','Final'};
  if (numel(index)<3), roles = roles([1,end]); endif
  for snapshot = 1:numel(index)
    body = reshape(cloud(snapshot,:,:),[],3);
    angle = linspace(0,2*pi,120).';
    radius = study.radii(index(snapshot),2);
    circle = radius*[cos(angle),sin(angle),zeros(size(angle))];
    enclosed = vecnorm(body,2,2)<=radius;
    panel = orbit_view(sprintf('%s  |  t = %.2f TU',roles{snapshot},run.t(index(snapshot))),'DU', ...
                       {body(!enclosed,:),body(enclosed,:),circle},{},[4,2,2],false);
    panel.series_style = {{'LineStyle','none','Marker','o','MarkerSize',3.1},mark('o',3.3),{'LineStyle','--','LineWidth',1.8}};
    panel.series_strength = [0.78,1,0.91];
    panel.fills = struct('x',circle(:,1),'y',circle(:,2),'color_index',2,'strength',0.08);
    panel.xlabel = '';
    if (snapshot>1), panel.ylabel = ''; endif
    spacing = 10^floor(log10(extent));
    stride = max(spacing,2*spacing*floor(extent/(3*spacing)));
    panel.x_ticks = [-stride,0,stride];
    panel.y_ticks = panel.x_ticks;
    panel.hide_grid = true;
    panel.x_limits = [-extent,extent];
    panel.y_limits = panel.x_limits;
    snapshots{snapshot} = panel;
  endfor
  snapshot_times = run.t(index);
  guides_x = [snapshot_times(:),snapshot_times(:),NaN(numel(index),1)].';
  guides_y = [zeros(numel(index),1),study.radii(index,2),NaN(numel(index),1)].';
  half_mass = line_view('','Enclosed mass through the collapse','Time [TU]','Enclosed mass radius [DU]', ...
                        [{guides_x(:)},repmat({run.t},1,4),{snapshot_times}], ...
                        [{guides_y(:)},num2cell(study.radii,1),{study.radii(index,2)}],{});
  half_mass.color_indices = [2,4,2,3,1,2];
  half_mass.series_style = {{'LineStyle','--','LineWidth',1.2},{'LineWidth',1.5},{'LineWidth',3.0}, ...
                            {'LineWidth',1.7,'LineStyle','--'},{'LineWidth',1.7},mark('o',5)};
  half_mass.series_strength = [0.66,0.92,1,0.92,0.88,1];
  half_mass = label_ends(half_mass,{'25%','50%','75%','90%'},[],2:5);
  half_mass.y_limits = [0,1.1*max(study.radii(:))];
  ratio = line_view('','Virial ratio during collapse','Time [TU]','2K / |W|',run.t, ...
                    [study.virial_ratio,ones(size(run.t))],{});
  ratio.series_style = {{'LineWidth',2},{'LineStyle','--','LineWidth',1}};
  ratio.annotations = note([0.5,1],'Virial balance',2,'left','bottom');
  top = [linspace(0.079,0.694,numel(index)).',repmat([0.542,0.270,0.381],numel(index),1)];
  collapse = panels('cluster',[snapshots,{half_mass,ratio}],[top;0.083,0.108,0.518,0.315;0.698,0.108,0.266,0.315]);
  collapse.canvas_aspect = 1.36;

  radius = line_view('','Change one parameter at a time','Time [TU]','Half-mass radius [DU]', ...
                     run.t,[study.radii(:,2),study.fine_radii(:,2),study.smooth_radii(:,2)], ...
                     {});
  radius.series_style = {{'LineWidth',2.7},{'LineStyle','--','LineWidth',1.8},{'LineStyle','-.','LineWidth',2.3}};
  radius.xlabel = '';
  delta = line_view('','Separation from the baseline','Time [TU]','|Radius change| [DU]',run.t, ...
                    visible_log(abs([study.fine_radii(:,2),study.smooth_radii(:,2)]-study.radii(:,2)),1e-6),{},'semilogy');
  delta.color_indices = [2,3];
  delta.series_style = radius.series_style(2:3);
  conservation = line_view('','Energy and angular momentum','Time [TU]','Relative deviation',run.t, ...
                           visible_log([study.conservation.energy.relative,study.conservation.angular_momentum.relative]), ...
                           {},'semilogy');
  conservation = label_ends(conservation,{'Energy'});
  angular_sample = round(0.56*numel(run.t));
  conservation.annotations(end+1) = note([run.t(angular_sample),2.6*conservation.y{2}(angular_sample)], ...
                                         'Angular momentum',2,'center','bottom');
  conservation.y_limits = [5e-15,2*max(conservation.y{1})];
  conservation.y_ticks = 10.^(-14:2:-4);
  softening = panels('softening',{radius,delta,conservation}, ...
                      [0.106,0.58,0.392,0.25;0.106,0.14,0.392,0.29;0.638,0.14,0.312,0.69]);
  softening.shared_key = make_key(radius,{'Baseline','Half the step','Double the softening'});
  views = {collapse,softening};
endfunction

function views = force_views(study)
  timing = line_view('','Measured force evaluation time','Bodies','Median wall time [s]',study.sizes,study.time,{},'loglog');
  timing.series_style = curve_styles(4);
  memory = line_view('','Dominant temporary arrays','Bodies','Estimated size [KiB]',study.sizes, ...
                      study.working_array_bytes_estimate(:,1:3)/1024,{},'loglog');
  memory.series_style = timing.series_style(1:3);
  if (numel(study.sizes)<=6)
    timing.x_ticks = study.sizes;
    memory.x_ticks = study.sizes;
    timing.x_tick_labels = arrayfun(@(count) sprintf('%d',count),study.sizes,'UniformOutput',false);
    memory.x_tick_labels = timing.x_tick_labels;
  endif
  scaling = panels('scaling',{timing,memory},[0.108,0.15,0.365,0.68;0.591,0.15,0.359,0.68]);
  scaling.shared_key = make_key(timing,{'Direct','Vectorized','Blocked','Octree'});

  labels = arrayfun(@(count) sprintf('N = %d',count),study.sizes,'UniformOutput',false);
  force_error = max(1e-8,study.tree_error);
  frontier = line_view('','Octree time versus force error','Relative RMS acceleration error','Median wall time [s]', ...
                        num2cell(force_error.',1),study.tree_time.',{},'loglog');
  frontier.series_style = curve_styles(numel(labels));
  frontier = label_ends(frontier,labels);
  frontier.x_ticks = 10.^(-8:2:0);
  tradeoff = line_view('','Opening ratio on the largest cloud','Opening ratio','Dimensionless diagnostic',study.theta, ...
                        visible_log([study.tree_error(end,:);study.tree_p90(end,:);study.tree_balance(end,:)].'), ...
                        {},'semilogy');
  tradeoff.series_style = curve_styles(3);
  tradeoff = label_ends(tradeoff,{'RMS','90th percentile','Net force'},[0.78,1.25,1]);
  tradeoff.y_ticks = 10.^(-14:2:0);
  tree = panels('tree',{frontier,tradeoff},[0.09,0.15,0.38,0.72;0.57,0.15,0.38,0.72]);

  sampled = study.sampling;
  keys = arrayfun(@(stride) sprintf('Stride %d',stride),sampled.stride,'UniformOutput',false);
  peak = line_view('','Sparse output can miss energy peaks','Integration step [TU]','Sampled peak relative energy error', ...
                    sampled.step,sampled.energy_error,{},'loglog');
  bytes = line_view('','Saved states and unchanged integration work','Integration step [TU]','Retained time and state [KiB]', ...
                     sampled.step,sampled.retained_state_bytes/1024,{},'loglog');
  peak.series_style = curve_styles(numel(keys));
  bytes.series_style = peak.series_style;
  peak.x_ticks = sampled.step;
  peak.x_limits = [min(sampled.step)/1.12,max(sampled.step)*1.12];
  bytes.x_ticks = peak.x_ticks;
  bytes.x_limits = peak.x_limits;
  sampling = panels('sampling',{peak,bytes},[0.09,0.15,0.38,0.68;0.57,0.15,0.38,0.68]);
  sampling.shared_key = make_key(peak,keys);
  views = {scaling,tree,sampling};
endfunction

function track = segments(first,last)
  track = NaN(3*rows(first),columns(first));
  track(1:3:end,:) = first;
  track(2:3:end,:) = last;
endfunction

function panel = orbit_view(title_text,unit,tracks,labels,colors,spatial)
  if (nargin<6), spatial = true; endif
  x = cellfun(@(track) track(:,1),tracks,'UniformOutput',false);
  y = cellfun(@(track) track(:,2),tracks,'UniformOutput',false);
  panel = line_view('',title_text,['x [',unit,']'],['y [',unit,']'],x,y,labels,'orbit');
  panel.color_indices = colors;
  if (spatial)
    panel.kind = 'orbit3';
    panel.z = cellfun(@(track) track(:,3),tracks,'UniformOutput',false);
  endif
endfunction

function page = panels(id,contents,positions)
  page = struct('id',id,'title',contents{1}.title,'panels',{contents},'panel_positions',positions);
endfunction

function annotation = note(position,label,series,alignment,vertical_alignment)
  position(end+1:3) = 0;
  annotation = struct('position',position,'label',label,'series',series, ...
                      'alignment',alignment,'vertical_alignment',vertical_alignment);
endfunction

function panel = label_ends(panel,labels,vertical_scale,indices)
  if (nargin<3 || isempty(vertical_scale)), vertical_scale = ones(size(labels)); endif
  if (nargin<4), indices = 1:numel(labels); endif
  log_x = strcmp(panel.kind,'loglog');
  columns_x = cellfun(@(values) values(:),panel.x,'UniformOutput',false);
  points = vertcat(columns_x{:});
  points = points(isfinite(points));
  if (isempty(points)), return; endif
  if (log_x), points = log10(points); endif
  extent = [min(points),max(points)];
  span = max(diff(extent),0.2);
  limits = extent+span*[-0.03,0.30];
  if (log_x), limits = 10.^limits; endif
  panel.x_limits = limits;
  for index = 1:numel(labels)
    series = indices(index);
    row = find(isfinite(panel.x{series}(:)) & isfinite(panel.y{series}(:)),1,'last');
    if (isempty(row)), continue; endif
    x = panel.x{series}(row);
    if (log_x), x *= 10^(0.025*span); else, x += 0.025*span; endif
    endpoint = note([x,panel.y{series}(row)*vertical_scale(index)],labels{index},series,'left','middle');
    if (isfield(panel,'annotations'))
      panel.annotations(end+1) = endpoint;
    else
      panel.annotations = endpoint;
    endif
  endfor
endfunction

function key = make_key(panel,labels,indices)
  if (nargin<3), indices = 1:numel(labels); endif
  colors = 1:numel(panel.x);
  if (isfield(panel,'color_indices')), colors = panel.color_indices; endif
  key = struct('labels',{labels},'colors',colors(indices),'styles',{panel.series_style(indices)});
endfunction

function styles = curve_styles(count)
  markers = {'o','s','^','d'};
  lines = {'-','--',':','-.'};
  styles = cell(1,count);
  for index = 1:count
    pattern = 1+mod(index-1,numel(markers));
    styles{index} = {'Marker',markers{pattern},'MarkerSize',4.5,'LineStyle',lines{pattern},'LineWidth',1.8};
  endfor
endfunction

function style = mark(symbol,size_value)
  style = {'LineStyle','none','Marker',symbol,'MarkerSize',size_value,'MarkerFaceColor','auto'};
endfunction

function values = visible_log(values,floor_value)
  if (nargin<2), floor_value = 1e-14; endif
  finite = isfinite(values);
  values(finite) = max(floor_value,values(finite));
endfunction

function values = after_epoch(values)
  values = nonempty(values(2:end));
endfunction

function values = nonempty(values)
  if (isempty(values)), values = NaN; endif
endfunction

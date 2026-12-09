function views = lagrange_views(data)
  geometry = data.geometry;
  horizontal = 'Rotating x [DU]';
  vertical = 'Rotating y [DU]';
  bounds = [.088,.580,.395,.303;.595,.580,.365,.303; ...
            .088,.108,.395,.313;.595,.108,.365,.313];

  field = geometry.global_field;
  global_map = map_view('global','Effective potential at z = 0',horizontal,vertical, ...
                        field.x,field.y,min(field.twice_potential,4.0),'2 Omega (cap 4)','heatmap');
  global_map.map_overlays = [overlay(geometry.primaries,[0,0],mark('o',4)), ...
                             overlay(geometry.points(:,1),geometry.points(:,2),mark('+',5),7)];
  global_map.text_overlays = struct('x',num2cell(geometry.points(:,1)+[0;0;0;.18;.18]), ...
                                   'y',num2cell(geometry.points(:,2)+[.15;-.16;.14;0;0]), ...
                                   'label',{'L1';'L2';'L3';'L4';'L5'},'color',[1,1,1]);
  global_map.color_limits = [2.98,4];
  global_map.equal_aspect = true;
  global_map.x_ticks = [-1,0,1];
  saddle = geometry.saddle_field;
  relative = saddle.twice_potential-geometry.critical_jacobi(1);
  level_sets = contour_tracks(saddle,relative,[-0.005,-0.002,0,0.002,0.005]);
  [grid_x,grid_y] = meshgrid(saddle.x,saddle.y);
  wire = mesh_lines(grid_x,grid_y,relative);
  critical = contour_tracks(saddle,relative,0);
  critical = cellfun(@(track) [track(:,1:2),zeros(rows(track),1);NaN,NaN,NaN],critical,'UniformOutput',false);
  local = tracks('saddle','L1 saddle | vertical relief exaggerated x3', ...
                 {wire,vertcat(critical{:}),[geometry.points(1,1),0,0]}, ...
                 [4,2,5],{stroke(.40),stroke(1.8),mark('o',4)},'orbit3');
  local.series_strength = [.56,1,1];
  local.z = cellfun(@(values) 3*values,local.z,'UniformOutput',false);
  local.orthographic_view = [33,27];
  local.xlabel = '';
  local.ylabel = '';
  local.hide_frame = true;
  local_map = tracks('contours','Critical level 2 Omega = C1',level_sets, ...
                     4*ones(1,numel(level_sets)),repeat_style(stroke(.8),numel(level_sets)),'orbit');
  for index = 1:numel(critical)
    local_map = add_track(local_map,critical{index},2,stroke(1.5));
  endfor
  local_map = add_track(local_map,[geometry.points(1,1),0],5,mark('o',4));
  equilibrium = equilibrium_panel(geometry);
  potential = panels('potential','Effective potential and equilibrium geometry', ...
                     {global_map,local,local_map,equilibrium},bounds);
  potential.shared_key = key({'Critical saddle level','Equilibrium / L1 center'}, ...
                             [2,5],{stroke(1.7),mark('o',5)});

  hill_labels = {'Both necks closed','L1 neck open','L1 and L2 necks open'};
  hill_panels = cell(1,4);
  for index = 1:3
    hill_panels{index} = hill_panel(geometry,geometry.hill_levels(index),hill_labels{index});
  endfor
  widths = line_view('width','Both necks open with a square-root law','Deficit C_i - C_J', ...
                    'Half-width on x = x_i [DU]',geometry.deficit, ...
                    [geometry.neck_half_width,geometry.quadratic_half_width],{},'loglog');
  widths.color_indices = [1,2,1,2];
  widths.series_style = {mark('o',3.3),mark('s',3.3),stroke(1.2,'--'),stroke(1.2,'--')};
  hill_panels{4} = widths;
  hill = panels('hill','Hill regions | opening the Earth-Moon passages',hill_panels,bounds);
  hill.shared_key = key({'Forbidden','Zero-speed boundary','L1 width','L2 width','Quadratic law'}, ...
                        [4,2,1,2,4],{mark('s',5),stroke(1.3),mark('o',4),mark('s',4),stroke(1,'--')});
  hill.shared_key.strengths = [.26,1,1,1,1];

  routh = routh_view(geometry);
  family = family_view(data,bounds);
  floquet = floquet_view(data,bounds);
  manifolds = manifold_view(data,bounds);
  stm = stm_view(data);
  views = {potential,hill,routh,family,floquet,manifolds,stm};
endfunction

function view = hill_panel(geometry,level,description)
  field = geometry.neck_field;
  allowed = field.twice_potential>=level;
  view = map_view('region',sprintf('%s  |  C_J = %.5f',description,level), ...
                  'Rotating x [DU]','Rotating y [DU]',field.x,field.y,double(allowed),'','categories');
  view.categories = {'Forbidden','Allowed'};
  view.category_colors = [4,4];
  view.category_strength = [.26,0];
  view.hide_colorbar = true;
  view.map_overlays = struct('x',{},'y',{},'style',{},'color_index',{});
  for track = contour_tracks(field,field.twice_potential,level)
    view.map_overlays(end+1) = overlay(track{1}(:,1),track{1}(:,2),stroke(1.35),2);
  endfor
  for index = 1:2
    center = geometry.points(index,1);
    view.map_overlays(end+1) = overlay([center,center],field.y([1,end]),stroke(.65,':'),4);
  endfor
  view.map_overlays(end+1) = overlay(geometry.points(1:2,1),[0,0],mark('+',7),5);
  view.map_overlays(end+1) = overlay(geometry.primaries(2),0,mark('o',5),4);
  view.equal_aspect = true;
  view.x_ticks = [.8,1,1.2];
  view.y_ticks = [-.2,0,.2];
  view.text_overlays = struct('x',{geometry.points(1,1),geometry.primaries(2),geometry.points(2,1)}, ...
                              'y',{.031,.031,.031},'label',{'L1','Moon','L2'});
endfunction

function view = equilibrium_panel(geometry)
  axes_tracks = {[-3.4,0;3.4,0],[0,-3.3;0,3.3]};
  spectrum = geometry.spectra([1,4],:);
  view = tracks('equilibria','Linear spectra: L1 has a real pair', ...
                [axes_tracks,{[real(spectrum(1,:)).',imag(spectrum(1,:)).'], ...
                              [real(spectrum(2,:)).',imag(spectrum(2,:)).']}], ...
                [4,4,5,1],{stroke(.7,':'),stroke(.7,':'),mark('x',6),mark('o',4)});
  view.xlabel = 'Re(lambda) [1/TU]';
  view.ylabel = 'Im(lambda) [1/TU]';
  view.annotations = [note([2.50,.36],'L1',3),note([.40,1.30],'L4 / L5',4)];
endfunction

function view = routh_view(geometry)
  study = geometry.stability;
  fraction = 100*study.mass;
  critical = 100*study.critical_mass;
  earth_moon = 100*geometry.mass_ratio;
  frequency = tracks('frequencies','Planar frequencies coalesce', ...
                     {[fraction,study.frequencies(:,1)],[fraction,study.frequencies(:,2)], ...
                      [critical,0;critical,1.05],[earth_moon,0;earth_moon,1.05],[critical,1/sqrt(2)]}, ...
                     [1,2,5,4,5],{stroke(1.5),stroke(1.5,'--'),stroke(.85,':'),stroke(.85,':'),mark('o',5)});
  frequency.xlabel = 'Secondary mass fraction [%]';
  frequency.ylabel = '|Im(lambda)| [1/TU]';
  frequency.annotations = [note([earth_moon+.44,.12],'Earth-Moon',4),note([critical+.92,.19], ...
                            sprintf('Routh %.5f%%',critical),3)];
  growth = tracks('growth','A growing quartet appears', ...
                  {[fraction,study.analytic_growth],[fraction(1:5:end),study.numeric_growth(1:5:end)], ...
                   [critical,0;critical,.4]},[5,1,5],{stroke(1.6),mark('o',3.3),stroke(.8,':')});
  growth.xlabel = frequency.xlabel;
  growth.ylabel = 'Max Re(lambda) [1/TU]';
  growth.annotations = note([2.00,.035],'No exponential growth',2);
  view = panels('routh','Triangular-point stability and the Routh transition',{frequency,growth}, ...
                [.105,.159,.372,.666;.582,.159,.372,.666]);
  view.shared_key = key({'Analytic frequency branches','Analytic growth','Numerical eigenvalues'}, ...
                        [1,5,1],{stroke(1.5),stroke(1.5),mark('o',4)});
endfunction

function view = family_view(data,bounds)
  family = data.family;
  positions = arrayfun(@(orbit) orbit.states(:,1:3),family,'UniformOutput',false);
  initial = horzcat(family.initial).';
  [z_start,order] = sort(initial(:,3));
  colors = [1,4,3,8,2,5,6];
  family_colors = colors(1+floor((0:numel(family)-1)*(numel(colors)-1)/max(1,numel(family)-1)));
  positions{end+1} = data.planar.states(:,1:3);
  positions{end+1} = data.points(1,:);
  styles = [repeat_style(stroke(1.25),numel(family)),{stroke(1.15,'--'),mark('+',7)}];
  styles{1} = stroke(2.0);
  indices = [family_colors,2,5];
  portrait = tracks('spatial','Northern L1 Halo family',positions,indices,styles,'orbit3');
  portrait.orthographic_view = [-32,23];
  portrait.projection_unit = 'DU';
  portrait.projected_x_ticks = [.7,.8];
  projection = @(cols) cellfun(@(state) state(:,cols),positions,'UniformOutput',false);
  elevation = tracks('elevation','Side view (x, z)',projection([1,3]),indices,styles,'orbit');
  elevation.ylabel = 'Rotating z [DU]';
  elevation = fit_orbit(elevation);
  plan = fit_orbit(tracks('plan','Plan view (x, y)',projection([1,2]),indices,styles,'orbit'));
  elevation.x_ticks = [.84,.92];
  plan.x_ticks = elevation.x_ticks;
  jacobi = arrayfun(@(check) check.jacobi(1),data.family_checks).';
  path = tracks('path','Jacobi constant along the branch', ...
                {[z_start,jacobi(order)],[initial(1,3),jacobi(1)]},[4,1],{line_mark(),mark('o',6)});
  path.xlabel = 'Prescribed initial height z0 [DU]';
  path.ylabel = 'Halo Jacobi constant C_J';
  view = panels('family','Northern L1 Halo family and planar Lyapunov control',{portrait,elevation,plan,path},bounds);
  labels = {sprintf('JPL seed z0 = %.3f DU',initial(1,3)),'Planar Lyapunov','L1'};
  key_colors = [1,2,5];
  key_styles = {stroke(2),stroke(1.15,'--'),mark('+',6)};
  if (numel(family)>1)
    labels = [labels(1),{sprintf('Continuation end z0 = %.3f DU',initial(end,3))},labels(2:end)];
    key_colors = [1,family_colors(end),2,5];
    key_styles = [key_styles(1),{stroke(1.25)},key_styles(2:end)];
  endif
  view.shared_key = key(labels,key_colors,key_styles);
endfunction

function view = floquet_view(data,bounds)
  seed = data.halo;
  planar = data.planar;
  [~,halo_order] = sort(abs(seed.multipliers));
  [~,flat_order] = sort(abs(planar.multipliers));
  halo_inside = seed.multipliers(halo_order(1:end-1));
  flat_inside = planar.multipliers(flat_order(1:end-1));
  angle_grid = linspace(0,2*pi,361).';
  unit = [cos(angle_grid),sin(angle_grid)];
  unit_view = tracks('unit','Floquet plane | unit circle detail', ...
                     {unit,[real(halo_inside),imag(halo_inside)],[real(flat_inside),imag(flat_inside)]}, ...
                     [4,1,2],{stroke(1.3,'--'),mark('o',5),mark('x',6)},'orbit');
  unit_view.xlabel = 'Re(multiplier)';
  unit_view.ylabel = 'Im(multiplier)';
  unit_view.x_limits = [-1.12,1.12];
  unit_view.y_limits = [-1.12,1.12];
  unit_view.x_ticks = [-1,0,1];
  unit_view.y_ticks = [-1,0,1];
  rank = (1:6).';
  amplitude = tracks('moduli','All six moduli, sorted within each orbit', ...
                     {[.5,1;6.5,1],[rank,abs(seed.multipliers(halo_order))], ...
                      [rank,abs(planar.multipliers(flat_order))]}, ...
                     [4,1,2],{stroke(1,':'),mark('o',7),mark('x',5)},'semilogy');
  amplitude.xlabel = 'Multiplier rank';
  amplitude.ylabel = '|multiplier|';
  amplitude.x_limits = [.5,6.5];
  amplitude.x_ticks = 1:6;
  amplitude.y_ticks = 10.^(-4:2:4);
  amplitude.y_limits = [1e-4,1e4];
  initial = horzcat(data.family.initial);
  [height,order] = sort(initial(3,:));
  rates = [data.family_checks.growth_rate];
  radius = [data.family_checks.radius];
  growth = tracks('rate','Floquet growth rate along the Halo family', ...
                  {[height(:),rates(order).'],[initial(3,1),rates(1)]},[4,1],{line_mark(),mark('o',6)});
  growth.xlabel = 'Initial height z0 [DU]';
  growth.ylabel = 'log(spectral radius) / T [1/TU]';
  period = [data.family.period];
  trend = tracks('trend','Amplification over one period', ...
                 {[period(:),radius(:)],[seed.period,data.halo_check.radius], ...
                  [planar.period,data.planar_check.radius]},[4,1,2],{line_mark(),mark('o',6),mark('x',7)},'semilogy');
  trend.xlabel = 'Period T [TU]';
  trend.ylabel = 'Spectral radius';
  view = panels('floquet','One orbit later | Floquet multipliers and instability',{unit_view,amplitude,growth,trend},bounds);
  view.shared_key = key({'Northern L1 Halo seed','Planar L1 Lyapunov','Halo continuation'}, ...
                        [1,2,4],{mark('o',5),mark('x',6),line_mark()});
endfunction

function view = manifold_view(data,bounds)
  branches = data.manifolds;
  branch_tracks = {branches.state};
  is_unstable = strcmp({branches.direction},'unstable');
  colors = 1+is_unstable;
  styles = repeat_style(stroke(1.15),numel(branches));
  styles(!is_unstable) = repeat_style(stroke(1.2,'--'),sum(!is_unstable));
  centers = {data.halo.states,data.points(1,:)};
  cloud = [branch_tracks,centers];
  color = [colors,5,5];
  style = [styles,{stroke(2),mark('+',6)}];
  spatial = tracks('ribbons','Manifold segments around the reference Halo',cloud,color,style,'orbit3');
  spatial.orthographic_view = [-30,28];
  spatial.projection_unit = 'DU';
  spatial.projected_x_ticks = [.7,.8];
  planar = tracks('projection','Plan view and section planes',cloud,color,style,'orbit');
  for gate = 1:2
    planar = add_track(planar,[data.gates(gate),-.16;data.gates(gate),.16],4,stroke(.9,':'));
  endfor
  planar = fit_orbit(planar);
  planar.x_ticks = data.gates;
  sections = cell(1,2);
  for gate = 1:2
    impacts = cell(1,2);
    for kind = 1:2
      hits = branches([branches.gate]==gate & is_unstable==(kind==2));
      raw = vertcat(zeros(0,6),hits.section_state);
      impacts{kind} = raw(:,2:3);
    endfor
    sections{gate} = tracks('section',sprintf('First hits at x = %.2f DU | %d samples', ...
                            data.gates(gate),sum(cellfun(@rows,impacts))), ...
                            impacts,[1,2],{mark('o',4.5),mark('x',5.5)},'orbit');
    sections{gate}.xlabel = 'Section y [DU]';
    sections{gate}.ylabel = 'Section z [DU]';
    sections{gate}.x_ticks = [-.1,0,.1];
  endfor
  section_x = vertcat(sections{1}.x{:},sections{2}.x{:});
  if (!isempty(section_x))
    section_y = vertcat(sections{1}.y{:},sections{2}.y{:});
    for gate = 1:2
      sections{gate}.x_limits = range_with_pad(section_x);
      sections{gate}.y_limits = range_with_pad(section_y);
    endfor
  endif
  view = panels('manifolds','Local transport | Halo manifold segments and first section hits', ...
                [{spatial,planar},sections],bounds);
  view.shared_key = key({'Stable / backward','Unstable / forward','Reference Halo','Section plane'}, ...
                        [1,2,5,4],{stroke(1.4,'--'),stroke(1.4),stroke(2),stroke(1,':')});
endfunction

function view = stm_view(data)
  check = data.halo_check.stm_check;
  step = check.increment;
  forward = check.forward_error;
  central = check.central_error;
  stm = line_view('difference','Finite differences versus the STM', ...
                  'Initial perturbation norm h','Derivative error (infinity norm)',step, ...
                  [forward,central,forward(1)*(step/step(1)),central(1)*(step/step(1)).^2],{},'loglog');
  stm.color_indices = [2,1,2,1];
  stm.series_style = {line_mark(),line_mark(),stroke(.8,':'),stroke(.8,':')};
  planar = data.planar_check.jacobi;
  halo = data.halo_check.jacobi;
  drift = line_view('drift','Jacobi drift over one period', ...
                    'Phase t / T','Absolute Jacobi drift',data.halo.t/data.halo.period, ...
                    [max(abs(halo-halo(1)),eps),max(abs(planar-planar(1)),eps)], ...
                    {'Halo','Planar Lyapunov'},'semilogy');
  drift.series_style = {stroke(1.25),stroke(1.25,'--')};
  drift.legend_location = 'northeast';
  drift.x_limits = [0,1];
  view = panels('stm','Numerical checks | differentiate the flow and monitor the integral',{stm,drift}, ...
                [.111,.157,.363,.667;.608,.157,.346,.667]);
  view.shared_key = key({'Centered difference','Forward difference','First- and second-order guides'}, ...
                        [1,2,4],{line_mark(),line_mark(),stroke(1,':')});
endfunction

function view = tracks(id,title_text,points,indices,styles,kind)
  if (nargin<6), kind = 'line'; endif
  values = @(column) cellfun(@(track) track(:,column),points,'UniformOutput',false);
  view = line_view(id,title_text,'Rotating x [DU]','Rotating y [DU]',values(1),values(2),{},kind);
  view.color_indices = indices;
  view.series_style = styles;
  if (strcmp(kind,'orbit3')), view.z = values(3); endif
endfunction

function view = add_track(view,points,index,style)
  view.x{end+1} = points(:,1);
  view.y{end+1} = points(:,2);
  view.color_indices(end+1) = index;
  view.series_style{end+1} = style;
endfunction

function view = panels(id,title_text,children,bounds)
  for index = 1:numel(children)
    children{index}.font_size = 6.7;
    children{index}.title_size = 7.7;
    children{index}.annotation_size = 6.8;
  endfor
  view = struct('id',id,'title',title_text,'panels',{children},'panel_positions',bounds);
  if (numel(children)==4), view.canvas_aspect = 1.15; endif
endfunction

function view = fit_orbit(view)
  view.x_limits = range_with_pad(vertcat(view.x{:}));
  view.y_limits = range_with_pad(vertcat(view.y{:}));
endfunction

function items = contour_tracks(field,values,levels)
  if (isscalar(levels)), levels = [levels,levels]; endif
  encoded = contourc(field.x,field.y,values,levels);
  items = {};
  column = 1;
  while (column<columns(encoded))
    count = encoded(2,column);
    items{end+1} = encoded(:,column+(1:count)).';
    column += count+1;
  endwhile
endfunction

function points = mesh_lines(grid_x,grid_y,grid_z)
  points = zeros(0,3);
  for index = 1:2:rows(grid_x)
    points = [points;grid_x(index,:).',grid_y(index,:).',grid_z(index,:).';NaN,NaN,NaN];
    points = [points;grid_x(:,index),grid_y(:,index),grid_z(:,index);NaN,NaN,NaN];
  endfor
endfunction

function limits = range_with_pad(values)
  limits = [min(values),max(values)];
  limits += max(.005,.09*diff(limits))*[-1,1];
endfunction

function item = overlay(horizontal,vertical,style,color)
  if (nargin<4), color = 4; endif
  item = struct('x',horizontal,'y',vertical,'style',{style},'color_index',color);
endfunction

function item = note(position,label,series)
  item = struct('position',position,'label',label,'series',series);
endfunction

function item = key(labels,colors,styles)
  item = struct('labels',{labels},'colors',colors,'styles',{styles},'width',.83);
endfunction

function style = mark(marker,size_value)
  style = {'LineStyle','none','Marker',marker,'MarkerSize',size_value,'LineWidth',.9};
endfunction

function style = stroke(width,pattern)
  if (nargin<2), pattern = '-'; endif
  style = {'LineWidth',width,'LineStyle',pattern};
endfunction

function style = line_mark()
  style = {'LineWidth',1.25,'Marker','o','MarkerSize',3.4};
endfunction

function styles = repeat_style(style,count)
  styles = repmat({style},1,count);
endfunction

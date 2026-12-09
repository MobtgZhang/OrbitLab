function views = chaos_views(data)
  views = [figure_eight(data),growth_views(data),section_view(data),atlas_views(data.atlas_study)];
endfunction

function views = figure_eight(data)
  times = data.eight.t/data.period;
  tracks = data.tracks;
  phases = [.05,.18,.36];
  frames = cell(1,3);
  for index = 1:3
    phase = phases(index);
    vertices = cellfun(@(track) interp1(times,track(:,1:2),phase,'spline'),tracks,'UniformOutput',false);
    hull = vertcat(vertices{[1:3,1]});
    trails = cellfun(@(track) interp1(times,track(:,1:2),linspace(phase-.045,phase,45),'spline'), ...
                     tracks,'UniformOutput',false);
    frame = orbit_panel(sprintf('t / T = %.2f',phase),{tracks{1}(:,1:2),hull,trails{:},vertices{:}}, ...
                       [4,4,1,2,3,1,2,3],{stroke(2),stroke(1.4,'--'),stroke(4),stroke(4),stroke(4), ...
                         filled_mark('o',7),filled_mark('s',7),filled_mark('d',7)});
    frame.series_strength = [.80,.67,ones(1,6)];
    frame.xlabel = '';
    frame.ylabel = 'Position [DU]';
    frame.x_limits = [-1.24,1.24];
    frame.y_limits = [-.57,.57];
    frame.x_ticks = -1:1;
    frame.y_ticks = [-.5,0,.5];
    if (index>1)
      frame.ylabel = '';
      frame.y_ticks = [];
    endif
    frames{index} = frame;
  endfor
  distance = trace('Cyclic exchange of pair distances','Time / period','Distance [DU]', ...
                   data.cycle/data.period,data.pair_distance,[1,2,3],{stroke(2),stroke(2,'--'),stroke(2,'-.')});
  distance.x_limits = [0,1];
  distance.y_limits = [.55,2.29];
  for phase = phases
    distance.x{end+1} = [phase,phase];
    distance.y{end+1} = distance.y_limits;
  endfor
  distance.color_indices = [1,2,3,4,4,4];
  distance.series_style(4:6) = {stroke(.85,':')};
  distance.series_strength = [1,1,1,.35,.35,.35];
  distance.annotations = [note([.013,2.12],'AB',1,'left'),note([.19,2.14],'BC',2),note([.47,2.14],'CA',3)];
  closure = trace('Time-shift residual','Time / period','Mismatch [DU]', ...
                  data.cycle/data.period,max(1e-15,data.choreography_error(:,2:3)),[2,3], ...
                  {stroke(1.4),stroke(1.4,'--')},'semilogy');
  closure.x_limits = [0,1];
  closure.y_limits = [1e-12,1e-6];
  closure.y_ticks = 10.^[-12,-10,-8,-6];
  plate = panels('figure_eight',[frames,{distance,closure}], ...
             [.082,.520,.273,.348;.384,.520,.273,.348;.686,.520,.273,.348; ...
              .082,.112,.474,.286;.673,.112,.286,.286]);
  plate.canvas_aspect = 1.48;
  plate.shared_key = key({'Body A','Body B','Body C'},[1,2,3], ...
                         {filled_mark('o',5),filled_mark('s',5),filled_mark('d',5)});
  views = {plate};
endfunction

function views = growth_views(data)
  circle = data.circle;
  pair = data.ftle;
  refined = data.ftle_refined;
  window = [0,24];
  rates = trace('Running finite-time exponent','Time [TU]','Growth rate [1/TU]', ...
                {circle.t,pair.t,refined.t,window},{circle.exponent,pair.exponent,refined.exponent,[0,0]}, ...
                [1,3,5,4],{stroke(2),stroke(2),stroke(1.1,'--'),stroke(.8,':')});
  rates.x_limits = window;
  totals = trace('Accumulated log stretch','','Cumulative log growth', ...
                 circle.t,[circle.log_growth,pair.log_growth],[1,3],{stroke(2),stroke(2)});
  totals.x_limits = window;
  segments = trace('Stretch between resets','Time [TU]','Distance / offset', ...
                   {circle.t,pair.t,window},{circle.segment_distance/circle.initial_distance, ...
                    pair.segment_distance/pair.initial_distance,[1,1]},[1,3,4], ...
                   {stroke(1.45),stroke(1.45),stroke(.9,':')},'semilogy');
  segments.x_limits = window;
  ftle = panels('ftle',{rates,totals,segments},[.085,.15,.47,.70;.665,.58,.285,.27;.665,.15,.285,.28]);
  ftle.shared_key = key({'Circular Kepler','CR3BP pair','CR3BP refined pair'},[1,3,5], ...
                        {stroke(2),stroke(2),stroke(1.15,'--')});
  exponents = data.qr.exponents;
  spectrum = trace('Six finite-time QR rates','Time [TU]','QR rate [1/TU]',data.qr.t,exponents,1:6, ...
                   {stroke(1.8),stroke(1.5,'--'),stroke(1.5,'-.'),stroke(1.5),stroke(1.5,'--'),stroke(1.5,'-.')});
  spectrum.x_limits = window;
  drift = trace('Volume residual','Time [TU]','Absolute rate sum [1/TU]',data.qr.t, ...
                max(1e-16,abs(sum(exponents,2))),4,{stroke(1.65)},'semilogy');
  drift.x_limits = window;
  qr = panels('spectrum',{spectrum,drift},[.078,.15,.52,.68;.704,.15,.248,.68]);
  qr.shared_key = key({'QR 1','QR 2','QR 3','QR 4','QR 5','QR 6'},1:6,spectrum.series_style);
  views = {ftle,qr};
endfunction

function views = section_view(data)
  study = data.return_study;
  options = data.atlas_study.overview.config;
  highlighted = study.highlight;
  family = cellfun(@(section) section.states(:,[1,4]),study.sections,'UniformOutput',false);
  [x,y] = coordinates(family);
  colors = [4,1,6,4,1,6,4,2,1,6,4,1,6,3,3,3,3,3,3];
  styles = repmat({mark('.',4.2)},size(colors));
  styles{highlighted} = mark('.',8);
  full = trace('Return map at fixed C_J = 3.05','x at crossing [DU]','v_x at crossing [DU/TU]',x,y,colors,styles);
  full.series_strength = [.88*ones(1,7),1,.88*ones(1,5),ones(1,6)];
  full.hide_grid = true;
  inset = full;
  inset.title = 'Lunar return curves at C_J = 3.05';
  inset.x_limits = [.854,.951];
  inset.y_limits = [-.26,.26];
  full.x{end+1} = inset.x_limits([1,2,2,1,1]);
  full.y{end+1} = inset.y_limits([1,1,2,2,1]);
  full.color_indices(end+1) = 4;
  full.series_strength(end+1) = .65;
  full.series_style{end+1} = stroke(.9,':');
  selected = study.tracks{highlighted};
  circle = unit_circle();
  moon = 1-options.mass_ratio;
  orbit = orbit_panel('Lunar orbit in rotating space', ...
                      {selected.y(:,1:2),study.sections{highlighted}.states(:,1:2), ...
                       options.collision_radii(2)*circle+[moon,0],[.85,0;1.13,0]}, ...
                      [2,2,5,4],{stroke(.9),mark('.',6),stroke(1.1),stroke(.8,':')});
  orbit.x_limits = [.85,1.13];
  orbit.y_limits = [-.11,.11];
  orbit.annotations = note([moon,.024],'Moon',3);
  full.title = 'Full return map';
  orbit.xlabel = '';
  section = panels('section',{inset,orbit,full},[.083,.116,.470,.753;.650,.585,.313,.285;.650,.116,.313,.334]);
  section.canvas_aspect = 1.44;
  section.shared_key = key({'Lunar seed family','Highlighted seed','Other seeds'},[1,2,3], ...
                           {mark('.',5),mark('.',7),mark('.',5)});
  views = {section};
endfunction

function views = atlas_views(study)
  overview = study.overview;
  zoom = study.refined;
  colors = [4,2,5,3,1,4,8];
  strengths = [.49,1,1,1,1,.12,1];
  labels = {'No event','Earth impact','Moon impact','Exit x < 0','Exit x >= 0','No section state','Numeric failure'};
  present = unique([overview.class(:);zoom.class(:)])+1;
  full = classified(overview,sprintf('Earth-Moon outcomes  |  C_J = %.2f  |  %.3g TU', ...
                                     overview.config.jacobi,overview.config.t_end), ...
                    overview.class,labels,colors,strengths);
  full.map_overlays = overlay(zoom.x([1,end,end,1,1]),zoom.vx([1,1,end,end,1]),stroke(2.2,'--'));
  detail = classified(zoom,'Lunar zoom',zoom.class,labels,colors,strengths);
  detail.ylabel = '';
  if (!isempty(study.witness))
    pair = study.witness;
    detail.map_overlays = overlay(mean(pair.x),pair.vx,mark('o',6));
  endif
  escape = panels('escape',{full,detail},[.103,.14,.38,.72;.581,.14,.38,.72]);
  escape.shared_key = key(labels(present),colors(present), ...
                          repmat({filled_mark('s',5)},1,numel(present)));
  escape.shared_key.strengths = strengths(present);

  time = zoom.time;
  time(zoom.class==0) = NaN;
  time_panel = scalar_map(zoom,'Time to impact or exit','Time [TU]',time,[0,zoom.config.t_end]);
  ftle_limits = [0,1];
  finite_ftle = zoom.ftle(isfinite(zoom.ftle));
  if (!isempty(finite_ftle)), ftle_limits = [min(0,min(finite_ftle)),max(.5,quantile(finite_ftle,.99))]; endif
  stretching = scalar_map(zoom,'Survivor stretching','FTLE [1/TU]',zoom.ftle,ftle_limits);
  stretching.heat_colormap = interp1(linspace(0,1,5), ...
                                    [44,21,75;96,46,133;167,68,131;230,126,92;255,226,133]/255, ...
                                    linspace(0,1,127));
  stretching.ylabel = '';
  diagnostics = panels('escape_time',{time_panel,stretching},[.103,.14,.36,.72;.596,.14,.34,.72]);

  maps = {study.step_change,study.spatial_change,study.late};
  valid = zoom.class<=4;
  masks = {valid & study.zoom.class<=4,valid,valid};
  changes = cell(1,3);
  titles = {'Step halving','Grid coarsening','Half-length horizon'};
  labels_change = {'Other comparable sample','Marked sample','Outside comparison'};
  for index = 1:3
    values = double(maps{index});
    values(!masks{index}) = 2;
    changes{index} = classified(zoom,titles{index},values,labels_change,[4,5,4],[.24,1,.07]);
    changes{index}.x_ticks = [.92,.97,1.02];
    if (index>1)
      changes{index}.ylabel = '';
      changes{index}.y_ticks = [];
    endif
  endfor
  comparison = panels('refinement',changes,[.081,.119,.265,.75;.389,.119,.265,.75;.697,.119,.265,.75]);
  comparison.shared_key = key(labels_change,[4,5,4],repmat({filled_mark('s',5)},1,3));
  comparison.shared_key.strengths = [.24,1,.07];
  fractions = study.neighbor_counts(:,1)./study.neighbor_counts(:,2);
  usable = fractions>0;
  neighbors = trace('Outcome disagreement','Initial x separation [DU]', ...
                    'Fraction of comparable pairs',study.separations(usable),fractions(usable),5, ...
                    {{'Marker','o','MarkerSize',4.5,'LineWidth',1.8}},'loglog');
  if (!any(usable))
    neighbors.kind = 'line';
    neighbors.x_limits = [0,diff(zoom.x([1,end]))];
    neighbors.y_limits = [0,1];
  endif
  jacobi = zoom.jacobi_residual;
  jacobi(jacobi==0) = 1e-16;
  residual = scalar_map(zoom,'Peak pre-event Jacobi residual','-log10 residual',-log10(jacobi),[3,12]);
  residual.heat_colormap = flipud(viridis(127));
  residual.color_ticks = [3,6,9,12];
  structure = panels('boundary_structure',{residual,neighbors},[.103,.15,.383,.71;.685,.15,.266,.71]);
  views = {escape,diagnostics,comparison,structure};
  if (!isempty(study.witness)), views{end+1} = witness_view(study.witness,zoom,labels,colors,strengths); endif
endfunction

function view = witness_view(pair,atlas,labels,colors,strengths)
  options = atlas.config;
  moon = 1-options.mass_ratio;
  earth = -options.mass_ratio;
  circle = unit_circle();
  cases = cellfun(@(run) run.y(:,1:2),pair.tracks,'UniformOutput',false);
  boundaries = {options.escape_radius*circle,options.collision_radii(1)*circle+[earth,0], ...
                options.collision_radii(2)*circle+[moon,0]};
  pair_colors = colors(pair.class+1);
  endpoints = {cases{1}(end,:),cases{2}(end,:)};
  path = orbit_panel('Neighboring flights', ...
                     [boundaries,cases,endpoints,{[moon,0],[earth,0]}], ...
                     [4,4,4,pair_colors,pair_colors,4,4], ...
                     {stroke(1.5,'--'),stroke(1.3),stroke(1.3),stroke(3.2),stroke(3.2), ...
                      filled_mark('o',7),filled_mark('s',7),mark('+',5),mark('+',5)});
  path.series_strength = [.58,.76,.76,ones(1,6)];
  path_points = vertcat(cases{:});
  path.x_limits = [min(path_points(:,1))-.28,max(path_points(:,1))+.28];
  path.y_limits = [min(path_points(:,2))-.28,max(path_points(:,2))+.28];
  path.annotations = [note([moon+.095,.08],'Moon',8,'left'),note([earth,.1],'Earth',9)];
  detail = classified(atlas,'Adjacent launch cells',atlas.class,labels,colors,strengths);
  dx = diff(pair.x);
  dv = diff(atlas.vx(1:2));
  detail.x_limits = [max(atlas.x(1),pair.x(1)-9*dx),min(atlas.x(end),pair.x(2)+9*dx)];
  detail.y_limits = [max(atlas.vx(1),pair.vx-9*dv),min(atlas.vx(end),pair.vx+9*dv)];
  detail.x_ticks = unique(round(linspace(detail.x_limits(1),detail.x_limits(2),4)*1000)/1000);
  detail.map_overlays = [overlay(pair.x(1),pair.vx,[mark('o',8),{'LineWidth',1.8}]), ...
                         overlay(pair.x(2),pair.vx,[mark('s',8),{'LineWidth',1.8}])];
  window = [0,pair.time(end)];
  gap = trace('Separation until first event','Time [TU]','Distance [DU]', ...
              {window,pair.time},{repmat(pair.distance(1),1,2),pair.distance},[4,1], ...
              {stroke(1.2,':'),stroke(2.6)},'semilogy');
  gap.x_limits = window;
  view = panels('scattering_pair',{path,detail,gap},[.095,.13,.475,.73;.672,.635,.278,.225;.672,.13,.278,.295]);
  view.shared_key = key(labels(pair.class+1),pair_colors,{filled_mark('o',6),filled_mark('s',6)});
endfunction

function view = classified(atlas,title_text,values,labels,colors,strengths)
  view = map_view('',title_text,'Initial x [DU]','Initial v_x [DU/TU]',atlas.x,atlas.vx,values,'','categories');
  view.categories = labels;
  view.category_colors = colors;
  view.category_strength = strengths;
  view.hide_colorbar = true;
  view.x_limits = atlas.x([1,end]);
  view.y_limits = atlas.vx([1,end]);
endfunction

function view = scalar_map(atlas,title_text,label,values,limits)
  view = map_view('',title_text,'Initial x [DU]','Initial v_x [DU/TU]',atlas.x,atlas.vx,values,label);
  view.color_limits = limits;
  view.x_limits = atlas.x([1,end]);
  view.y_limits = atlas.vx([1,end]);
endfunction

function view = orbit_panel(title_text,tracks,colors,styles)
  [x,y] = coordinates(tracks);
  view = trace(title_text,'Rotating x [DU]','Rotating y [DU]',x,y,colors,styles,'orbit');
  view.hide_grid = true;
endfunction

function view = trace(title_text,xlabel_text,ylabel_text,x,y,colors,styles,kind)
  if (nargin<8), kind = 'line'; endif
  view = line_view('',title_text,xlabel_text,ylabel_text,x,y,{},kind);
  view.color_indices = colors;
  view.series_style = styles;
endfunction

function [x,y] = coordinates(tracks)
  x = cellfun(@(track) track(:,1),tracks,'UniformOutput',false);
  y = cellfun(@(track) track(:,2),tracks,'UniformOutput',false);
endfunction

function view = panels(id,children,positions)
  for index = 1:numel(children)
    children{index}.font_size = 6.7;
    children{index}.title_size = 7.7;
    children{index}.annotation_size = 6;
  endfor
  view = struct('id',id,'title',strrep(id,'_',' '),'panels',{children},'panel_positions',positions);
  view.pdf_cairo_scale = struct('font',1.65,'marker',.42);
endfunction

function result = key(labels,colors,styles)
  width = min(.84,sum(.050+.008*cellfun(@numel,labels)));
  result = struct('labels',{labels},'colors',colors,'styles',{styles},'font_size',6,'width',width);
endfunction

function style = mark(symbol,size_value)
  style = {'Marker',symbol,'MarkerSize',size_value,'LineStyle','none'};
endfunction

function style = filled_mark(symbol,size_value)
  style = [mark(symbol,size_value),{'MarkerFaceColor','auto'}];
endfunction

function style = stroke(width,kind)
  if (nargin<2), kind = '-'; endif
  style = {'LineWidth',width,'LineStyle',kind};
endfunction

function result = overlay(x,y,style)
  result = struct('x',x,'y',y,'style',{style});
endfunction

function result = note(position,label,series,alignment)
  if (nargin<4), alignment = 'center'; endif
  result = struct('position',position,'label',label,'series',series,'alignment',alignment);
endfunction

function points = unit_circle()
  theta = linspace(0,2*pi,321).';
  points = [cos(theta),sin(theta)];
endfunction

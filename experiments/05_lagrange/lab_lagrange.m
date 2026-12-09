function [data, metrics, views, motion] = lab_lagrange(config)
  catalog = jpl_periodic_orbits();
  planar = jpl_periodic_orbits(fullfile(orbitlab_root(),'data','periodic_orbits','earth-moon-lyapunov-l1.json'));
  mass = catalog.mass_ratio;
  [points,spectra] = lagrange_points(mass);
  seed = catalog.states(end,:);
  halo = periodic_orbit(seed,catalog.period(end),mass,'halo');
  flat = periodic_orbit(planar.states(end,:),planar.period(end),mass,'lyapunov');
  orbits = repmat(halo,1,config.continuation_count);
  for index = 2:config.continuation_count
    previous = orbits(index-1);
    start = previous.initial;
    start(3) += 0.003;
    orbits(index) = periodic_orbit(start,previous.period,mass,'halo');
  endfor
  branches = orbit_manifolds(halo,[1,65,135,210],1e-5,config.manifold_time);
  x = linspace(-1.5,1.5,251);
  y = linspace(-1.2,1.2,211);
  [X,Y] = meshgrid(x,y);
  twice = X.^2+Y.^2+2*(1-mass)./hypot(X+mass,Y)+2*mass./hypot(X-1+mass,Y);
  [~,~,potential] = cr3bp(0,halo.initial,mass);
  jacobi = 2*potential - sum(halo.initial(4:6).^2);
  closeness = zeros(5,1);
  for index = 1:5
    closeness(index) = norm(cr3bp(0,[points(index,:).';zeros(3,1)],mass));
  endfor
  states = [{orbits.states},{flat.states}];
  labels = arrayfun(@(orbit) sprintf('Halo z0=%.3f',orbit.initial(3)),orbits,'UniformOutput',false);
  labels{end+1} = 'Planar Lyapunov';
  views = {map_view('hill','Earth-Moon Hill regions at the L1 Halo Jacobi constant','Rotating x [DU]','Rotating y [DU]', ...
                    x,y,double(twice>=jacobi),'Hill region','categories'), ...
           map_view('potential','Earth-Moon CR3BP effective potential','Rotating x [DU]','Rotating y [DU]', ...
                    x,y,min(twice,5),'2 Omega (clipped at 5)','contour'), ...
           line_view('family','Differentially corrected Earth-Moon L1 family','Rotating x [DU]','Rotating y [DU]', ...
                     coordinate(states,1),coordinate(states,2),labels,'orbit3'), ...
           line_view('manifolds','Stable and unstable L1 Halo manifold segments','Rotating x [DU]','Rotating y [DU]', ...
                     coordinate({branches.state},1),coordinate({branches.state},2),{},'orbit3'), ...
           line_view('equilibria','Earth-Moon equilibrium eigenvalues','Real part [1/TU]','Imaginary part [1/TU]', ...
                     num2cell(real(spectra.'),1),imag(spectra.'),{'L1','L2','L3','L4','L5'},'points'), ...
           line_view('floquet','Halo family: Floquet multipliers','Initial z [DU]','Spectral radius', ...
                     arrayfun(@(orbit) orbit.initial(3),orbits).',arrayfun(@(orbit) max(abs(orbit.multipliers)),orbits).')};
  views{1}.categories = {'Forbidden','Allowed'};
  views{1}.markers = points;
  views{2}.markers = points;
  views{3}.z = coordinate(states,3);
  views{4}.z = coordinate({branches.state},3);
  views{4}.groups = findgroups_manifolds(branches);
  mass_grid = linspace(0.02,0.06,41).';
  growth = zeros(size(mass_grid));
  for index = 1:numel(mass_grid)
    [~,eigenvalues] = lagrange_points(mass_grid(index));
    growth(index) = max(real(eigenvalues(4,:)));
  endfor
  views{7} = line_view('routh','Triangular equilibrium stability across the Routh threshold', ...
                       'Secondary mass fraction','Maximum real L4 eigenvalue [1/TU]',mass_grid,growth);
  metrics = struct('equilibrium_max_residual',max(closeness),'halo_closure',halo.closure, ...
                   'planar_closure',flat.closure,'halo_jacobi_error',abs(jacobi-catalog.jacobi(end)), ...
                   'halo_period_error',abs(halo.period-catalog.period(end)), ...
                   'routh_threshold',(1-sqrt(23/27))/2);
  data = struct('catalog',catalog,'halo',halo,'planar',flat,'family',orbits,'manifolds',branches, ...
                'points',points,'spectra',spectra,'jacobi',jacobi,'mass_grid',mass_grid,'growth',growth);
  motion = motion_view(halo.t,{halo.states(:,1:3),repmat(points(1,:),numel(halo.t),1)}, ...
                       {'L1 Halo','L1 equilibrium'},'Earth-Moon rotating','DU');
endfunction

function values = coordinate(tracks,column)
  values = cellfun(@(states) states(:,column),tracks,'UniformOutput',false);
endfunction

function groups = findgroups_manifolds(branches)
  groups = 1+strcmp({branches.direction},'unstable');
endfunction

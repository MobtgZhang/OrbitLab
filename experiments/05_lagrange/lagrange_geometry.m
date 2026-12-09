function geometry = lagrange_geometry(mass)
  [points,spectra] = lagrange_points(mass);
  equilibria = [points,zeros(5,3)];
  critical = cr3bp_jacobi(equilibria,mass);
  residual = arrayfun(@(index) norm(cr3bp(0,equilibria(index,:).',mass)),1:5);
  primaries = [-mass,1-mass];
  hill_levels = [critical(1)+0.006,mean(critical(1:2)),critical(2)-0.006];
  global_field = hill_field(linspace(-1.48,1.48,561),linspace(-1.15,1.15,441),mass);
  neck_field = hill_field(linspace(0.73,1.25,441),linspace(-0.25,0.25,421),mass);
  saddle_field = hill_field(points(1,1)+linspace(-0.021,0.021,25),linspace(-0.041,0.041,25),mass);
  deficit = logspace(-6,-2,31).';
  neck_width = zeros(numel(deficit),2);
  quadratic_width = neck_width;
  for gate = 1:2
    position = points(gate,:).';
    [~,~,hessian] = cr3bp_potential(position,mass);
    quadratic_width(:,gate) = sqrt(deficit/-hessian(2,2));
    for level = 1:numel(deficit)
      residual_at = @(height) 2*cr3bp_potential(position+[0;height;0],mass)-critical(gate)+deficit(level);
      neck_width(level,gate) = fzero(residual_at,[0,2*quadratic_width(level,gate)]);
    endfor
  endfor

  routh = (1-sqrt(23/27))/2;
  mass_grid = unique([linspace(0.003,0.072,115),mass,routh]).';
  discriminant = 1-27*mass_grid.*(1-mass_grid);
  lower = sqrt(complex((-1+sqrt(complex(discriminant)))/2));
  upper = sqrt(complex((-1-sqrt(complex(discriminant)))/2));
  numeric_growth = zeros(size(mass_grid));
  spectral_error = numeric_growth;
  for index = 1:numel(mass_grid)
    [~,spectrum] = lagrange_points(mass_grid(index));
    numeric_growth(index) = max(real(spectrum(4,:)));
    exact = [lower(index),-lower(index),upper(index),-upper(index),1i,-1i];
    spectral_error(index) = max(min(abs(spectrum(4,:).'-exact),[],2));
  endfor
  stability = struct('critical_mass',routh,'mass',mass_grid,'discriminant',discriminant, ...
                     'frequencies',abs(imag([lower,upper])),'analytic_growth',max(abs(real([lower,upper])),[],2), ...
                     'numeric_growth',numeric_growth,'max_error',max(spectral_error));
  geometry = struct('mass_ratio',mass,'primaries',primaries,'points',points,'spectra',spectra, ...
                    'equilibrium_residual',residual,'critical_jacobi',critical,'hill_levels',hill_levels, ...
                    'global_field',global_field,'neck_field',neck_field,'saddle_field',saddle_field, ...
                    'deficit',deficit,'neck_half_width',neck_width,'quadratic_half_width',quadratic_width, ...
                    'stability',stability);
endfunction

function field = hill_field(horizontal,vertical,mass)
  [grid_x,grid_y] = meshgrid(horizontal,vertical);
  twice = cr3bp_jacobi([grid_x(:),grid_y(:),zeros(numel(grid_x),4)],mass);
  field = struct('x',horizontal,'y',vertical,'twice_potential',reshape(twice,size(grid_x)));
endfunction

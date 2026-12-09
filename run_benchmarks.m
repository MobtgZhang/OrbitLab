function results = run_benchmarks(profile)
  if (nargin==0), profile = 'standard'; endif
  if (exist('lab_catalog','file')!=2), startup; endif
  switch profile
    case 'standard'
      periods = 20;
      sizes = [32,96,192];
    case 'long'
      periods = [100,1000];
      sizes = [64,192,384];
    case 'heavy'
      periods = [100,1000,10000];
      sizes = [128,384,768];
    otherwise
      error('OrbitLab:UnknownProfile','Unknown benchmark profile: %s',profile);
  endswitch
  results = cell(1,numel(periods)+1);
  for index = 1:numel(periods)
    results{index} = orbitlab('integrators',struct('periods',periods(index),'dt',0.05));
  endfor
  results{end} = orbitlab('nbody',struct('sizes',sizes,'repeats',3));
endfunction

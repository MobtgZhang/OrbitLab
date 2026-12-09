function result = run_experiment(options)
  if (nargin==0), options = struct(); endif
  root = fileparts(fileparts(fileparts(mfilename('fullpath'))));
  addpath(root);
  startup;
  result = orbitlab('perturbations',options);
endfunction

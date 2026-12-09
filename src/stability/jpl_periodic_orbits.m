function catalog = jpl_periodic_orbits(path)
  if (nargin == 0), path = fullfile(orbitlab_root(),'data','periodic_orbits','earth-moon-halo-l1-n.json'); endif
  response = jsondecode(fileread(path));
  expected = {'x';'y';'z';'vx';'vy';'vz';'jacobi';'period';'stability'};
  if (! isfield(response,'data') || ! isequal(response.fields(:),expected))
    error('OrbitLab:InvalidCatalog','Unexpected JPL periodic-orbit schema');
  endif
  values = response.data;
  if (iscell(values))
    raw = values;
    values = NaN(numel(raw),9);
    for row = 1:numel(raw)
      fields = raw{row};
      for column = 1:9
        field = fields{column};
        if (ischar(field)), field = str2double(field); endif
        values(row,column) = field;
      endfor
    endfor
  endif
  if (columns(values) != 9 || isempty(values) || ! all(isfinite(values(:))))
    error('OrbitLab:InvalidCatalog','Expected nine finite fields per periodic orbit');
  endif
  catalog = struct('mass_ratio',str2double(response.system.mass_ratio),'states',values(:,1:6), ...
                   'jacobi',values(:,7),'period',values(:,8),'stability',values(:,9), ...
                   'signature',response.signature);
endfunction

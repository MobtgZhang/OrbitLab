function [sources, context] = lab_provenance(lab, config)
  constants_source = orbit_constants().source;
  sources = {};
  context = struct('epoch',[],'time_scale','model_time','units','normalized', 'frame','inertial');
  switch lab
    case 'kepler'
      context.frame = 'central inertial';
    case 'integrators'
      context.frame = 'central inertial';
      sources = {'https://doi.org/10.1016/0375-9601(90)90092-3','https://doi.org/10.1016/0771-050X(80)90013-3'};
    case 'nbody'
      sources = {de421_manifest(),constants_source,'https://doi.org/10.1038/324446a0'};
      context = struct('epoch',2459001.5,'time_scale','TDB (solar system) and model time', ...
                       'frame','barycentric inertial','units','AU, Julian year, solar mass or normalized');
    case 'chaos'
      sources = {catalog_manifest('earth-moon-halo-l1-n'),'https://doi.org/10.2307/2661357', ...
                 'https://doi.org/10.1007/BF02128236','https://doi.org/10.1007/BF02128237'};
      context.frame = 'barycentric inertial (figure eight) and rotating (CR3BP)';
    case 'lagrange'
      sources = {catalog_manifest('earth-moon-halo-l1-n'),catalog_manifest('earth-moon-lyapunov-l1')};
      context.frame = 'Earth-Moon barycentric rotating';
    case {'transfer','perturbations','relativity'}
      sources = {constants_source};
      context.units = 'km, s, km/s';
      context.frame = 'Earth-centered inertial';
      if (strcmp(lab,'relativity')), context.frame = 'heliocentric Mercury orbital plane'; endif
    case 'resonance'
      context.frame = 'reduced phase space and heliocentric planar';
      context.units = 'radian and normalized time; asteroid semimajor axis in AU';
      sources = {'https://doi.org/10.1017/CBO9781139174817'};
    case 'missions'
      paths = {config.earth_file,config.mars_file};
      for index = 1:numel(paths)
        absolute = canonicalize_file_name(paths{index});
        metadata_file = [absolute,'.metadata.json'];
        entry = struct('file',absolute,'sha256',hash('sha256',fileread(absolute)));
        if (exist(metadata_file,'file'))
          entry.request = jsondecode(fileread(metadata_file));
        elseif (strcmp(fileparts(absolute),fullfile(orbitlab_root(),'data','ephemerides')))
          entry.request = de421_manifest();
        endif
        sources{end+1} = entry;
      endfor
      sources{end+1} = constants_source;
      context = struct('epoch',config.departures(1),'time_scale','TDB', ...
                       'frame','Sun-centered Ecliptic J2000','units','km, s, km/s, JD');
  endswitch
endfunction

function manifest = de421_manifest()
  manifest = jsondecode(fileread(fullfile(orbitlab_root(),'data','ephemerides','de421.json')));
endfunction

function manifest = catalog_manifest(name)
  manifest = jsondecode(fileread(fullfile(orbitlab_root(),'data','periodic_orbits',[name,'.json.metadata.json'])));
endfunction

function config = lab_settings(lab)
  config = struct('seed',2026,'theme','light','plot',true,'formats',{{'png'}}, ...
                  'animate',false,'frames',48,'fps',24,'output',fullfile(orbitlab_root(),'results'));
  [labs,folders] = lab_catalog();
  index = find(strcmp(lab,labs),1);
  if (isempty(index)), error('OrbitLab:UnknownLab','Unknown laboratory: %s',lab); endif
  source(fullfile(orbitlab_root(),'experiments',folders{index},'config.m'));
endfunction

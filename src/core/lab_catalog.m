function [labs, folders] = lab_catalog()
  labs = {'kepler','integrators','nbody','chaos','lagrange','transfer', ...
          'perturbations','resonance','missions','relativity'};
  folders = arrayfun(@(index) sprintf('%02d_%s',index,labs{index}),1:numel(labs),'UniformOutput',false);
endfunction

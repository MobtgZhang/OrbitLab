function [potential, gradient, hessian] = cr3bp_potential(position, mass_ratio)
  offsets = [position + [mass_ratio;0;0], position - [1-mass_ratio;0;0]];
  distances = sqrt(sum(offsets.^2,1));
  if (any(distances == 0)), error('OrbitLab:Singularity', 'State lies at a primary'); endif
  mass = [1-mass_ratio, mass_ratio];
  centrifugal = diag([1,1,0]);
  potential = sum(position(1:2).^2)/2 + sum(mass./distances);
  gradient = centrifugal*position - offsets*(mass./distances.^3).';
  if (nargout > 2)
    hessian = centrifugal;
    for primary = 1:2
      offset = offsets(:,primary);
      radius = distances(primary);
      hessian += mass(primary)/radius^3 * (3*(offset/radius)*(offset/radius).' - eye(3));
    endfor
  endif
endfunction

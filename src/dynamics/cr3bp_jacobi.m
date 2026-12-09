function jacobi = cr3bp_jacobi(states,mass_ratio)
  position = states(:,1:3);
  radii = [vecnorm(position+[mass_ratio,0,0],2,2),vecnorm(position-[1-mass_ratio,0,0],2,2)];
  jacobi = sum(position(:,1:2).^2,2) + 2*(1-mass_ratio)./radii(:,1) + ...
           2*mass_ratio./radii(:,2) - sum(states(:,4:6).^2,2);
endfunction

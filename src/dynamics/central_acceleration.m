function rate = central_acceleration(position, gm)
  radius = norm(position);
  if (radius == 0), error('OrbitLab:Singularity', 'Central body singularity'); endif
  rate = -gm * position / radius^3;
endfunction

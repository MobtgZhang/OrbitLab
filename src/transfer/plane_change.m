function delta_v = plane_change(initial_speed, final_speed, angle)
  delta_v = sqrt((final_speed-initial_speed).^2 + 4*initial_speed.*final_speed.*sin(angle/2).^2);
endfunction

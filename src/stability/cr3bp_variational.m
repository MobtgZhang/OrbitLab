function rate = cr3bp_variational(time, augmented, mass_ratio)
  [state_rate,jacobian] = cr3bp(time,augmented(1:6),mass_ratio);
  rate = [state_rate; (jacobian*reshape(augmented(7:end),6,6))(:)];
endfunction

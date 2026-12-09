function data = vectorization(sizes,repeats)
  data = nbody_scaling(sizes,repeats,[]);
  data.methods = data.methods(1:3);
  data.time = data.time(:,1:3);
  data.relative_error = data.relative_error(:,1:3);
  data.working_array_bytes_estimate = data.working_array_bytes_estimate(:,1:3);
  data = rmfield(data,{'theta','tree_time','tree_error','tree_p90','tree_balance'});
endfunction

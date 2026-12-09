function mask = pareto_front(objectives)
  mask = all(isfinite(objectives),2);
  candidates = find(mask).';
  for index = candidates
    comparison = objectives(candidates,:) - objectives(index,:);
    mask(index) = ! any(all(comparison<=0,2) & any(comparison<0,2));
  endfor
endfunction

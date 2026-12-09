function transfer = bi_elliptic(first, second, intermediate, gm)
  if (intermediate <= max(first,second))
    error('OrbitLab:InvalidTransfer','Intermediate apoapsis must exceed both circular radii');
  endif
  outbound = hohmann(first,intermediate,gm);
  inbound = hohmann(intermediate,second,gm);
  burns = [outbound.burns(1),outbound.burns(2)+inbound.burns(1),inbound.burns(2)];
  transfer = struct('burns',burns,'delta_v',sum(abs(burns)),'time',outbound.time+inbound.time);
endfunction

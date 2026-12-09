function transfer = hohmann(first, second, gm)
  validateattributes([first,second,gm],{'numeric'},{'vector','numel',3,'real','finite','positive'});
  axis_length = (first+second)/2;
  start_speed = sqrt(gm*(2/first-1/axis_length));
  end_speed = sqrt(gm*(2/second-1/axis_length));
  burns = [start_speed-sqrt(gm/first),sqrt(gm/second)-end_speed];
  transfer = struct('burns',burns,'delta_v',sum(abs(burns)),'time',pi*sqrt(axis_length^3/gm), ...
                    'initial_velocity',[0,start_speed,0],'end_velocity',[0,-end_speed,0]);
endfunction

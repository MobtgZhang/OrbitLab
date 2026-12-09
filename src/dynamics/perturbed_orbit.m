function rate = perturbed_orbit(time, state, params)
  position = state(1:3);
  velocity = state(4:6);
  radius = norm(position);
  gm = params.gm;
  acceleration = central_acceleration(position, gm);
  if (isfield(params, 'J2') && params.J2 != 0)
    vertical = position(3)^2/radius^2;
    acceleration += (1.5*params.J2*gm*params.radius^2/radius^5) * ...
                    position.*(5*vertical-[1;1;3]);
  endif
  if (isfield(params, 'third_body'))
    third = params.third_body;
    center_offset = third.position(time)(:);
    offset = center_offset-position;
    acceleration += central_acceleration(center_offset, third.gm) - central_acceleration(offset, third.gm);
  endif
  if (isfield(params, 'drag'))
    drag = params.drag;
    relative = velocity - cross([0;0;drag.rotation], position);
    density = drag.rho_ref*exp(-(radius-drag.ref_radius)/drag.scale_height);
    acceleration -= (drag.cd_area_mass/2) * density * norm(relative) * relative;
  endif
  if (isfield(params, 'radiation'))
    radiation = params.radiation;
    offset = position-radiation.position(time)(:);
    acceleration -= central_acceleration(offset, radiation.accel_ref*radiation.distance_ref^2);
  endif
  if (isfield(params, 'light_speed'))
    acceleration += gm/(params.light_speed^2 * radius^3) * ...
                    ((4*gm/radius-dot(velocity,velocity))*position + 4*dot(position,velocity)*velocity);
  endif
  rate = [velocity; acceleration];
endfunction

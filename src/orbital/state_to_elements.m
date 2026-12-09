function elements = state_to_elements(position, velocity, gm)
  validateattributes(gm, {'numeric'}, {'scalar','real','finite','positive'});
  pack_state(position(:).',velocity(:).');
  position = position(:);
  velocity = velocity(:);
  radius = norm(position);
  momentum = cross(position,velocity);
  if (radius == 0 || norm(momentum) <= eps*radius*norm(velocity))
    error('OrbitLab:InvalidElements', 'Radial trajectories have undefined classical elements');
  endif
  h = norm(momentum);
  normal = momentum/h;
  node = cross([0;0;1],normal);
  ev = cross(velocity,momentum)/gm - position/radius;
  e = norm(ev);
  p = h^2/gm;
  inc = atan2(norm(node),normal(3));
  equatorial = norm(node)<1e-12;
  circular = e<1e-12;
  raan = 0;
  if (equatorial), node = [1;0;0]; else, raan = mod(atan2(node(2),node(1)),2*pi); endif
  argp = 0;
  if (circular)
    e = 0;
    nu = oriented_angle(node,position,normal);
  else
    argp = oriented_angle(node,ev,normal);
    nu = oriented_angle(ev,position,normal);
  endif
  if (abs(e-1) < 1e-12), e = 1; endif
  a = p/(1-e^2);
  apoapsis = Inf;
  period = Inf;
  if (e < 1)
    apoapsis = p/(1-e);
    period = 2*pi*sqrt(a^3/gm);
  endif
  elements = struct('a',a,'p',p,'e',e,'i',inc,'raan',raan,'argp',argp,'nu',nu, ...
                    'periapsis',p/(1+e),'apoapsis',apoapsis,'period',period, ...
                    'escape_speed',sqrt(2*gm/radius),'equatorial',equatorial,'circular',circular);
endfunction

function angle = oriented_angle(start, finish, normal)
  angle = mod(atan2(dot(cross(start,finish),normal),dot(start,finish)),2*pi);
endfunction

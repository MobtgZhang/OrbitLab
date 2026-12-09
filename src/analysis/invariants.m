function output = invariants(result)
  system = result.metadata.system;
  params = system.params;
  output = struct('energy',[],'angular_momentum',[],'linear_momentum',[],'center_of_mass',[],'jacobi',[]);
  samples = numel(result.t);
  switch system.model
    case 'twobody'
      position = reshape(result.q, samples, 3);
      velocity = reshape(result.v, samples, 3);
      output.energy = sum(velocity.^2,2)/2 - params.gm./sqrt(sum(position.^2,2));
      output.angular_momentum = cross(position,velocity,2);
    case 'perturbed'
      position = result.y(:,1:3);
      velocity = result.y(:,4:6);
      radius = sqrt(sum(position.^2,2));
      if (! any(isfield(params,{'drag','third_body','radiation','light_speed'})))
        output.energy = sum(velocity.^2,2)/2-params.gm./radius;
        if (isfield(params,'J2') && params.J2 != 0)
          output.energy += params.gm*params.J2*params.radius^2/2 * ...
                           (3*(position(:,3)./radius).^2-1)./radius.^3;
        else
          output.angular_momentum = cross(position,velocity,2);
        endif
      endif
    case 'cr3bp'
      position = reshape(result.q, samples, 3);
      velocity = reshape(result.v, samples, 3);
      mass = params.mass_ratio;
      first = position + [mass,0,0];
      second = position - [1-mass,0,0];
      output.jacobi = sum(position(:,1:2).^2,2) + 2*(1-mass)./sqrt(sum(first.^2,2)) + ...
                      2*mass./sqrt(sum(second.^2,2)) - sum(velocity.^2,2);
    case 'nbody'
      masses = system.masses(:);
      output.energy = sum(sum(result.v.^2,3).*masses.',2)/2;
      output.linear_momentum = zeros(samples,3);
      output.angular_momentum = zeros(samples,3);
      weighted = zeros(samples,3);
      for body = 1:numel(masses)
        position = reshape(result.q(:,body,:), samples, 3);
        velocity = reshape(result.v(:,body,:), samples, 3);
        output.linear_momentum += masses(body)*velocity;
        output.angular_momentum += masses(body)*cross(position,velocity,2);
        weighted += masses(body)*position;
        for other = body+1:numel(masses)
          if (masses(body)*masses(other) == 0), continue; endif
          separation = position - reshape(result.q(:,other,:), samples, 3);
          output.energy -= system.G*masses(body)*masses(other) ./ ...
                           sqrt(sum(separation.^2,2) + params.softening^2);
        endfor
      endfor
      if (sum(masses)>0), output.center_of_mass = weighted/sum(masses); endif
  endswitch
endfunction

function [node,periapsis,axis_length,eccentricity,longitude] = orbit_elements_series(states,gm)
  position = states(:,1:3);
  velocity = states(:,4:6);
  radius = sqrt(sum(position.^2,2));
  speed2 = sum(velocity.^2,2);
  momentum = cross(position,velocity,2);
  ev = cross(velocity,momentum,2)/gm - position./radius;
  eccentricity = sqrt(sum(ev.^2,2));
  axis_length = 1./(2./radius-speed2/gm);
  node = unwrap(atan2(momentum(:,1),-momentum(:,2)));
  periapsis = unwrap(atan2(ev(:,2),ev(:,1)));
  if (nargout > 4)
    cosine = (1-radius./axis_length)./max(eccentricity,eps);
    sine = sum(position.*velocity,2)./max(eccentricity,eps)./sqrt(gm*axis_length);
    eccentric_anomaly = atan2(sine,min(1,max(-1,cosine)));
    longitude = unwrap(periapsis+eccentric_anomaly-eccentricity.*sin(eccentric_anomaly));
  endif
endfunction

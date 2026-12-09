function [longitude,latitude] = ground_track(position,time,rotation,theta_epoch)
  spin = theta_epoch+rotation*time(:);
  longitude = mod(atan2(position(:,2),position(:,1))-spin+pi,2*pi)-pi;
  latitude = atan2(position(:,3),hypot(position(:,1),position(:,2)));
endfunction

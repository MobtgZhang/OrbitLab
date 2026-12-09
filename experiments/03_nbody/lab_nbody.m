function [data, metrics, views, motion] = lab_nbody(config)
  validateattributes(config.years,{'numeric'},{'scalar','real','finite','positive'});
  validateattributes(config.sizes,{'numeric'},{'vector','nonempty','integer','finite','>=',2,'increasing'});
  validateattributes(config.repeats,{'numeric'},{'scalar','integer','finite','positive'});
  validateattributes(config.cluster_bodies,{'numeric'},{'scalar','integer','finite','>=',8});
  validateattributes(config.encounter_samples,{'numeric'},{'scalar','integer','finite','>=',3});

  [data,metrics] = nbody_studies(config);
  views = nbody_views(data);
  track = data.solar_tracks(1:6);
  names = {'Sun','Mercury','Venus','Earth','Moon','Mars'};
  motion = motion_view(data.solar.t,track,names,'Barycentric Ecliptic J2000','AU','Julian yr');
endfunction

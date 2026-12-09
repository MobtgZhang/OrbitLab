function [data,metrics,views,motion] = lab_relativity(config)
  constants = orbit_constants();
  gm = constants.gm_sun;
  elements = struct('a',0.38709893*constants.au_km,'e',0.205630,'i',0,'raan',0,'argp',0,'nu',0);
  [position,velocity] = elements_to_state(elements,gm);
  period = 2*pi*sqrt(elements.a^3/gm);
  initial = [position,velocity].';
  c = constants.light_speed_km_s/sqrt(config.effect_multiplier);
  base = struct('gm',gm);
  corrected = struct('gm',gm,'light_speed',c);
  options = struct('integrator','rk45','t_end',config.periods*period,'max_step',period*config.step_fraction, ...
                   'dt',period*config.step_fraction,'rtol',3e-13,'atol',1e-13,'events',@apsis_event,'output_stride',4);
  newton = propagate(@(time,state) perturbed_orbit(time,state,base),initial,options);
  einstein = propagate(@(time,state) perturbed_orbit(time,state,corrected),initial,options);
  finer_options = options;
  finer_options.max_step = period*config.step_fraction/2;
  finer_options.rtol = 9e-14;
  finer_options.atol = 5e-14;
  refined = propagate(@(time,state) perturbed_orbit(time,state,corrected),initial,finer_options);
  century_conversion = 100*constants.julian_year_s*180/pi*3600;
  [newton_fit,newton_t,newton_phase] = perihelion_fit(newton,century_conversion);
  [rel_fit,rel_t,rel_phase] = perihelion_fit(einstein,century_conversion);
  refined_fit = perihelion_fit(refined,century_conversion);
  theory = (6*pi*gm/(elements.a*(1-elements.e^2)*c^2))/period*century_conversion;
  day = 86400;
  arcs = {newton.y(:,1:3)/constants.au_km,einstein.y(:,1:3)/constants.au_km};
  views = {line_view('apsides',sprintf('Mercury apsidal precession (1PN strength x%.3g)',config.effect_multiplier), ...
                     'Model time [day]','Perihelion angle change [arcsec]', ...
                     {newton_t/day,rel_t/day,rel_t/day}, ...
                     {newton_phase,rel_phase,theory*rel_t/(100*constants.julian_year_s)}, ...
                     {'Newtonian','1PN','First-order theory'}), ...
           line_view('geometry','Mercury Newtonian and 1PN heliocentric orbits','x [AU]','y [AU]', ...
                     {arcs{1}(:,1),arcs{2}(:,1)},{arcs{1}(:,2),arcs{2}(:,2)},{'Newtonian','1PN'},'orbit'), ...
           line_view('comparison','Mercury perihelion convergence','Numerical setting','Precession [arcsec/Julian century]', ...
                     (1:4).',[newton_fit;rel_fit;refined_fit;theory],{},'points')};
  views{3}.ticks = {'Newtonian','1PN base','1PN refined','Theory'};
  metrics = struct('newton_precession_arcsec_century',newton_fit,'pn_precession_arcsec_century',rel_fit, ...
                   'refined_precession_arcsec_century',refined_fit,'theory_arcsec_century',theory, ...
                   'relative_theory_error',abs(refined_fit-theory)/theory,'observed_perihelia',numel(rel_t));
  data = struct('newtonian',newton,'one_pn',einstein,'refined',refined,'perihelion_t',rel_t, ...
                'perihelion_arcseconds',rel_phase,'initial',initial,'period',period);
  common = linspace(0,min(newton.t(end),3*period),500).';
  tracks = {interp1(newton.t,arcs{1},common),interp1(einstein.t,arcs{2},common)};
  motion = motion_view(common/day,tracks,{'Newtonian','1PN'},'Heliocentric orbital plane','AU','day');
endfunction

function [rate,time,phase] = perihelion_fit(result,conversion)
  if (! strcmp(result.status,'success') || numel(result.events)<3)
    error('OrbitLab:PerihelionFailure','Need three resolved perihelion events');
  endif
  states = [result.events.state].';
  time = [result.events.time].';
  angle = unwrap(atan2(states(:,2),states(:,1)));
  trend = polyfit(time-time(1),angle-angle(1),1);
  rate = trend(1)*conversion;
  phase = (angle-angle(1))*180/pi*3600;
  time -= time(1);
endfunction

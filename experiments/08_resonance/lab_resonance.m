function [data,metrics,views,motion] = lab_resonance(config)
  ratios = [2,3/2,2.07];
  mean_motions = [2,3,2;1,2,1];
  strength = 0.025;
  offsets = [0.2,0.35,2.0]*sqrt(strength);
  options = struct('t_end',2*pi*config.periods,'dt',config.dt,'integrator','leapfrog','output_stride',10);
  states = cell(1,3);
  diagnostics = cell(1,3);
  refined_spans = zeros(1,3);
  semimajor = ratios.^(2/3);
  refined_options = options;
  refined_options.dt = options.dt/2;
  refined_options.output_stride = 2*options.output_stride;
  acceleration = @(angle) -strength*sin(angle);
  rhs = @(time,state) [state(2);acceleration(state(1))];
  for index = 1:3
    state = [0.4;offsets(index)];
    states{index} = propagate(rhs,state,options,acceleration);
    diagnostics{index} = resonance_angle(states{index}.t,states{index}.y(:,1));
    refined = propagate(rhs,state,refined_options,acceleration);
    refined_report = resonance_angle(refined.t,refined.y(:,1));
    refined_spans(index) = refined_report.span;
  endfor
  t = states{1}.t;
  laplace = propagate(@(time,state) [state(2);-0.012*sin(state(1)-pi)],[pi+0.2;0.03], ...
                      options,@(angle) -0.012*sin(angle-pi));
  laplace_report = resonance_angle(laplace.t,laplace.y(:,1));
  scan_axis = linspace(2.1,3.45,config.scan_size);
  ecc = linspace(0.04,0.33,config.scan_size);
  scan = asteroid_scan(scan_axis,ecc,config);
  labels = {'2:1 bounded','3:2 bounded','Near 2:1 rotating'};
  angles = cellfun(@(report) report.continuous,diagnostics,'UniformOutput',false);
  frequency = cellfun(@(report) report.frequency,diagnostics,'UniformOutput',false);
  amplitude = cellfun(@(report) max(eps,report.spectrum),diagnostics,'UniformOutput',false);
  displacement = cellfun(@(run) run.y(:,2),states,'UniformOutput',false);
  views = {line_view('critical_angles','First-order resonant pendulum: critical angles','Model time [TU]','Unwrapped angle [rad]',t,angles,labels), ...
           line_view('spectrum','Resonant pendulum: detrended angle spectrum','Frequency [cycles/TU]','Amplitude [rad]',frequency,amplitude,labels,'semilogy'), ...
           line_view('phase_space','Resonant pendulum: island and circulation','Wrapped angle [rad]','Conjugate momentum [1/TU]', ...
                     cellfun(@(report) report.wrapped,diagnostics,'UniformOutput',false),displacement,labels,'points'), ...
           line_view('laplace','Reduced Laplace resonance: lambda Io - 3 lambda Europa + 2 lambda Ganymede', ...
                     'Model time [TU]','Angle about pi [rad]',laplace.t,laplace_report.continuous-pi), ...
           map_view('asteroids','Circular Jupiter model: asteroid eccentricity excursion','Initial semimajor axis [AU]', ...
                    'Initial eccentricity',scan_axis,ecc,scan,'Maximum absolute eccentricity change')};
  longitude_in = t;
  longitude_out = cell(size(angles));
  tracks = {[cos(longitude_in),sin(longitude_in),zeros(size(t))]};
  for index = 1:3
    longitude_out{index} = (mean_motions(2,index)*longitude_in+angles{index})/mean_motions(1,index);
    tracks{end+1} = semimajor(index)*[cos(longitude_out{index}),sin(longitude_out{index}),zeros(size(t))];
  endfor
  metrics = struct('two_one_span_rad',diagnostics{1}.span,'three_two_span_rad',diagnostics{2}.span, ...
                   'near_ratio_span_rad',diagnostics{3}.span,'laplace_span_rad',laplace_report.span, ...
                   'max_angle_span_change_at_half_step_rad',max(abs(refined_spans-cellfun(@(report) report.span,diagnostics))), ...
                   'asteroid_scan_max_delta_e',max(scan(:)));
  data = struct('reduced',{states},'diagnostics',{diagnostics},'asteroid_eccentricity_change',scan, ...
                'asteroid_semimajor',scan_axis,'asteroid_eccentricity',ecc,'longitude_in',longitude_in, ...
                'longitude_out',{longitude_out},'laplace',laplace_report,'laplace_time',laplace.t, ...
                'refined_angle_spans',refined_spans);
  motion = motion_view(t,tracks,[{'Inner reference'},labels],'Reduced circular position reconstruction','DU');
endfunction

function amplitude = asteroid_scan(axes, eccentricities, config)
  [initial_axis,initial_ecc] = meshgrid(axes,eccentricities);
  initial_axis = initial_axis(:).'; initial_ecc = initial_ecc(:).';
  radius = initial_axis.*(1-initial_ecc);
  position = [radius;zeros(size(radius))];
  velocity = [zeros(size(radius));sqrt((1+initial_ecc)./radius)];
  period = 2*pi*5.2044^(3/2);
  duration = min(config.periods,30)*period;
  steps = ceil(duration/config.dt);
  step = duration/steps;
  amplitude = zeros(size(initial_axis));
  time = 0;
  force = jovian_force(position,time,period);
  for index = 1:steps
    half_velocity = velocity+step/2*force;
    position += step*half_velocity;
    time += step;
    force = jovian_force(position,time,period);
    velocity = half_velocity+step/2*force;
    if (mod(index,8)==0 || index==steps)
      radius = sqrt(sum(position.^2,1));
      speed2 = sum(velocity.^2,1);
      eccentricity_vector = (speed2-1./radius).*position - sum(position.*velocity,1).*velocity;
      amplitude = max(amplitude,abs(sqrt(sum(eccentricity_vector.^2,1))-initial_ecc));
    endif
  endfor
  amplitude = reshape(amplitude,numel(eccentricities),numel(axes));
endfunction

function force = jovian_force(position,time,period)
  jupiter = 5.2044*[cos(2*pi*time/period);sin(2*pi*time/period)];
  relative = jupiter-position;
  force = -position./sum(position.^2,1).^(3/2) + 0.0009548 * ...
          (relative./(sum(relative.^2,1)+0.01^2).^(3/2) - jupiter/norm(jupiter)^3);
endfunction

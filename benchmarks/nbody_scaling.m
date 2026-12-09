function data = nbody_scaling(sizes, repeats, angles, cluster)
  methods = {'direct','vectorized','blocked','tree'};
  timing = zeros(numel(sizes),numel(methods));
  error_value = timing;
  memory = timing;
  tree_error = zeros(numel(sizes),numel(angles));
  tree_time = tree_error;
  tree_p90 = tree_error;
  tree_balance = tree_error;
  for row = 1:numel(sizes)
    bodies = sizes(row);
    position = randn(bodies,3);
    masses = ones(bodies,1)/bodies;
    accurate = nbody_acceleration(position,masses,1);
    for method = 1:numel(methods)
      [timing(row,method),error_value(row,method)] = measure(position,masses,accurate,repeats, ...
                                        struct('method',methods{method},'theta',0.55,'block_size',32));
    endfor
    for index = 1:numel(angles)
      [tree_time(row,index),tree_error(row,index),approximate] = measure(position,masses,accurate,repeats, ...
                                                struct('method','tree','theta',angles(index)));
      local = sort(vecnorm(approximate-accurate,2,2)./max(realmin,vecnorm(accurate,2,2)));
      tree_p90(row,index) = local(ceil(0.9*bodies));
      tree_balance(row,index) = norm(masses.'*approximate)/sum(masses.*vecnorm(accurate,2,2));
    endfor
    memory(row,:) = 8*[4*bodies,5*bodies^2,5*bodies*min(bodies,32),NaN];
  endfor
  data = struct('sizes',sizes(:),'methods',{methods},'time',timing,'relative_error',error_value, ...
                'working_array_bytes_estimate',memory,'theta',angles(:),'tree_time',tree_time, ...
                'tree_error',tree_error,'tree_p90',tree_p90,'tree_balance',tree_balance,'repeats',repeats);
  if (nargin >= 4), data.sampling = sampling_study(cluster,repeats); endif
endfunction

function study = sampling_study(system,repeats)
  steps = [0.01;0.02;0.04];
  strides = [1,5,25];
  timing = zeros(numel(steps),numel(strides));
  energy = timing;
  momentum = timing;
  retained = timing;
  calls = timing;
  endpoint_difference = timing;
  for row = 1:numel(steps)
    for column = 1:numel(strides)
      options = struct('integrator','verlet','dt',steps(row),'t_end',2,'output_stride',strides(column));
      samples = zeros(repeats,1);
      for repeat = 1:repeats
        start = tic();
        result = simulate(system,options);
        samples(repeat) = toc(start);
        if (! strcmp(result.status,'success')), error('OrbitLab:BenchmarkFailed','%s',result.reason); endif
      endfor
      report = analyze_conservation(result);
      energy(row,column) = max(report.energy.relative);
      momentum(row,column) = max(report.angular_momentum.relative);
      timing(row,column) = median(samples);
      calls(row,column) = result.stats.force_calls;
      retained(row,column) = 8*(numel(result.t)+numel(result.y));
      if (column==1), endpoint = result.y(end,:); endif
      endpoint_difference(row,column) = norm(result.y(end,:)-endpoint);
    endfor
  endfor
  study = struct('step',steps,'stride',strides,'seconds',timing,'energy_error',energy, ...
                 'angular_momentum_error',momentum,'force_calls',calls,'retained_state_bytes',retained, ...
                 'endpoint_difference',endpoint_difference);
endfunction

function [seconds,relative,computed] = measure(position,masses,accurate,repeats,options)
  timings = zeros(repeats,1);
  for repeat = 1:repeats
    start = tic();
    computed = nbody_acceleration(position,masses,1,options);
    timings(repeat) = toc(start);
  endfor
  seconds = median(timings);
  relative = norm(computed-accurate,'fro')/norm(accurate,'fro');
endfunction

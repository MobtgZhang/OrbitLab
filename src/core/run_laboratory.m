function result = run_laboratory(lab,config)
  [names,folders] = lab_catalog();
  index = find(strcmp(lab,names),1);
  if (isempty(index)), error('OrbitLab:UnknownLab','Unknown laboratory: %s',lab); endif
  experiment = fullfile(orbitlab_root(),'experiments',folders{index});
  old_path = path();
  path_cleanup = onCleanup(@() path(old_path));
  addpath(experiment);
  old_rng = rng();
  random_cleanup = onCleanup(@() rng(old_rng));
  rng(config.seed,'twister');
  parent = fullfile(config.output,lab);
  [created,message] = mkdir(parent);
  if (! created), error('OrbitLab:OutputError','%s',message); endif
  stamp = strftime('%Y%m%dT%H%M%SZ',gmtime(time()));
  directory = tempname(parent,[stamp,'-']);
  [created,message] = mkdir(directory);
  if (! created), error('OrbitLab:OutputError','%s',message); endif
  directory = canonicalize_file_name(directory);
  figures = fullfile(directory,'figures');
  [created,message] = mkdir(figures);
  if (! created), error('OrbitLab:OutputError','%s',message); endif
  metadata = environment_metadata();
  metadata.lab = lab;
  metadata.status = 'running';
  metadata.config = portable_data(config);
  write_text(fullfile(directory,'config.json'),[jsonencode(metadata.config),newline]);
  write_metadata(directory,metadata);
  try
    timer = tic();
    [data,metrics,views,motion] = feval(['lab_',lab], config);
    metadata.compute_seconds = toc(timer);
    metadata.models = describe_models(data);
    [metadata.sources, metadata.context] = lab_provenance(lab, config);
    metadata.figure_count = 0;
    if (config.plot)
      export_views(views,figures,config);
      metadata.figure_count = numel(views);
    endif
    if (config.animate)
      animate_motion(motion,fullfile(directory,[lab,'.mp4']),config);
    endif
    if (strcmp(lab,'kepler'))
      write_text(fullfile(directory,'demo_verlet.csv'), ...
                 ['t,x,y,vx,vy,energy_error,angular_momentum_error,position_error',newline]);
      dlmwrite(fullfile(directory,'demo_verlet.csv'),data.verlet_metrics,'-append','precision','%.16g');
    endif
    data = portable_data(data);
    save('-mat7-binary',fullfile(directory,'states.mat'),'data','views','motion');
    fields = fieldnames(metrics);
    table = ['metric,value',newline];
    summary = sprintf('# %s\n\nSee `experiments/%s/README.md` for the model and method.\n\n',lab,folders{index});
    summary = [summary,sprintf('| Metric | Value |\n| --- | ---: |\n')];
    for field = fields.'
      key = field{1};
      table = [table,sprintf('%s,%.16g\n',key,metrics.(key))];
      summary = [summary,sprintf('| `%s` | %.10g |\n',key,metrics.(key))];
    endfor
    write_text(fullfile(directory,'metrics.csv'),table);
    write_text(fullfile(directory,'summary.md'),summary);
    metadata.status = 'success';
    write_metadata(directory,metadata);
  catch err
    metadata.status = 'failed';
    metadata.reason = err.message;
    write_metadata(directory,metadata);
    rethrow(err);
  end_try_catch
  result = struct('lab',lab,'directory',directory,'metrics',metrics,'views',{views},'motion',motion,'metadata',metadata);
  fprintf('%s  %s\n',lab,directory);
endfunction

function write_metadata(directory,metadata)
  write_text(fullfile(directory,'metadata.json'),[jsonencode(metadata),newline]);
endfunction

function models = describe_models(data)
  models = struct();
  for field = fieldnames(data).'
    item = data.(field{1});
    if (isstruct(item) && isscalar(item) && isfield(item,'metadata') && isfield(item.metadata,'system'))
      models.(field{1}) = portable_data(item.metadata);
      models.(field{1}).status = item.status;
      models.(field{1}).reason = item.reason;
      if (strcmp(item.status,'failed')), error('OrbitLab:SimulationFailed','%s: %s',field{1},item.reason); endif
    endif
  endfor
endfunction

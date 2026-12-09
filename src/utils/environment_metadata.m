function metadata = environment_metadata()
  [code,commit] = system(['git -C ',shell_quote(orbitlab_root()),' rev-parse HEAD 2>/dev/null']);
  if (code != 0), commit = ''; endif
  [code,status] = system(['git -C ',shell_quote(orbitlab_root()),' status --porcelain 2>/dev/null']);
  [~,cpu] = system('lscpu 2>/dev/null');
  model = regexp(cpu,'(?m)^Model name:\s*(.+)$','tokens','once');
  if (isempty(model)), model = {''}; endif
  os = computer();
  if (exist('/etc/os-release','file'))
    release = regexp(fileread('/etc/os-release'),'(?m)^PRETTY_NAME="?([^"\n]+)','tokens','once');
    if (! isempty(release)), os = release{1}; endif
  endif
  metadata = struct('git_commit',strtrim(commit),'git_dirty',code==0 && ! isempty(strtrim(status)), ...
                    'octave',version(),'model_version','1.0.0','platform',computer(),'os',os, ...
                    'cpu',model{1},'blas',version('-blas'),'openblas_threads',getenv('OPENBLAS_NUM_THREADS'), ...
                    'omp_threads',getenv('OMP_NUM_THREADS'),'utc',strftime('%Y-%m-%dT%H:%M:%SZ',gmtime(time())));
endfunction

function result = orbitlab(command, overrides)
  if (nargin<1), command = 'list'; endif
  if (nargin<2), overrides = struct(); endif
  if (exist('lab_catalog','file') != 2), startup; endif
  labs = lab_catalog();
  switch lower(command)
    case 'list'
      result = labs;
      for index = 1:numel(labs), fprintf('%02d  %s\n',index,labs{index}); endfor
    case {'all','gallery'}
      result = cell(size(labs));
      if (strcmpi(command,'gallery'))
        overrides = defaults(overrides,struct('animate',true,'frames',24));
        overrides.plot = true;
        overrides.formats = {'png'};
      endif
      for index = 1:numel(labs)
        result{index} = orbitlab(labs{index},overrides);
        if (strcmpi(command,'gallery')), publish_gallery(result{index}); endif
      endfor
    case 'workbench'
      result = orbitlab_workbench();
    otherwise
      if (! any(strcmpi(command,labs))), error('OrbitLab:UnknownLab','Unknown command: %s',command); endif
      lab = lower(command);
      settings = lab_settings(lab);
      for key = fieldnames(overrides).'
        if (! isfield(settings,key{1})), error('OrbitLab:InvalidOptions','Unknown setting: %s',key{1}); endif
      endfor
      result = run_laboratory(lab,defaults(overrides,settings));
  endswitch
endfunction

function publish_gallery(result)
  root = fullfile(orbitlab_root(),'gallery');
  [~,id] = fileparts(result.directory);
  entry = struct('run_id',id,'lab',result.lab,'figure_count',result.metadata.figure_count, ...
                 'run_directory',result.directory,'metrics',result.metrics);
  destination = fullfile(root,'figures',result.lab);
  if (! isfolder(destination)), mkdir(destination); endif
  copyfile(fullfile(result.directory,'figures','*.png'),destination);
  write_text(fullfile(destination,'run.json'),[jsonencode(entry),newline]);
  if (result.metadata.config.animate)
    copyfile(fullfile(result.directory,[result.lab,'.mp4']),fullfile(root,'animations'));
    write_text(fullfile(root,'animations',[result.lab,'.json']),[jsonencode(entry),newline]);
  endif
endfunction

%!test
%! root = tempname(); mkdir(root);
%! cleanup = onCleanup(@() rmdir(root,'s'));
%! first = orbitlab('kepler',struct('output',root,'periods',1,'formats',{{'png','svg','pdf'}}));
%! second = orbitlab('kepler',struct('output',root,'periods',1,'plot',false));
%! assert(! strcmp(first.directory,second.directory));
%! metadata = jsondecode(fileread(fullfile(first.directory,'metadata.json')));
%! assert(metadata.status,'success');
%! assert(metadata.figure_count>=6);
%! assert(exist(fullfile(first.directory,'figures','conics.png'),'file'),2);
%! assert(exist(fullfile(first.directory,'figures','conics.svg'),'file'),2);
%! assert(exist(fullfile(first.directory,'figures','conics.pdf'),'file'),2);
%! states = load(fullfile(first.directory,'states.mat'));
%! assert(states.data.circle.t(end),2*pi);
%! raw = dlmread(fullfile(first.directory,'demo_verlet.csv'),',',1,0);
%! assert(columns(raw),8);
%! assert(raw(1,:),[0,1,0,0,1,0,0,0]);

%!test
%! system = scenario_binary_star();
%! system.velocities = zeros(2,3);
%! result = simulate(system,struct('integrator','rk45','max_step',0.005,'t_end',3,'collision_radius',0.3));
%! assert(result.status,'terminated');
%! assert(result.events(1).kind,'collision');
%! assert(norm(result.y(end,1:3)-result.y(end,4:6)),0.3,1e-10);
%! assert(result.t(end),result.events(1).time);

%!test
%! output = tempname(); mkdir(output);
%! cleanup = onCleanup(@() rmdir(output,'s'));
%! run = orbitlab('lagrange',struct('output',output,'plot',false,'continuation_count',2, ...
%!                                  'manifold_phases',4));
%! archive = load(fullfile(run.directory,'states.mat'),'data','views');
%! study = archive.data;
%! geometry = study.geometry;
%! assert({archive.views{1}.id,archive.views{end}.id},{'potential','stm'});
%! assert(numel(archive.views),7);
%! assert(all(diff(geometry.critical_jacobi(1:4))<0));
%! assert(all(diff(geometry.hill_levels)<0));
%! assert(geometry.hill_levels(2)>geometry.critical_jacobi(2));
%! assert(geometry.hill_levels(2)<geometry.critical_jacobi(1));
%! fit = diff(log(geometry.neck_half_width(1:2,:)))./diff(log(geometry.deficit(1:2)));
%! assert(fit,[0.5,0.5],1e-4);
%! assert(geometry.neck_half_width(1,:)./geometry.quadratic_half_width(1,:),[1,1],1e-4);
%! routh = geometry.stability;
%! assert(routh.critical_mass,0.0385208965,1e-10);
%! assert(routh.max_error<1e-6);
%! assert(max(routh.numeric_growth(routh.mass<routh.critical_mass))<1e-10);
%! assert(routh.numeric_growth(end)>0.2);
%! assert(study.family(2).initial(3)-study.family(1).initial(3),-0.006,1e-14);
%! assert(run.metrics.family_max_closure<1e-7);
%! assert(run.metrics.family_max_symplectic_defect<1e-6);
%! assert(run.metrics.family_max_reciprocal_defect<1e-6);
%! assert(run.metrics.halo_jacobi_drift<1e-9 && run.metrics.planar_jacobi_drift<1e-9);
%! assert(run.metrics.halo_period_error<1e-7 && run.metrics.planar_period_error<1e-7);
%! assert(run.metrics.halo_jacobi_error<1e-8 && run.metrics.planar_jacobi_error<1e-8);
%! assert(run.metrics.halo_stability_index_error<1e-5 && run.metrics.planar_stability_index_error<1e-5);
%! check = study.halo_check.stm_check;
%! assert(check.central_error(1)/check.central_error(2),100,1);
%! assert(check.forward_error(1)/check.forward_error(2),10,.2);
%! assert(min(check.central_error)<1e-8);
%! assert(run.metrics.manifold_branch_count,16);
%! assert(run.metrics.manifold_gate_residual<1e-10);
%! assert(run.metrics.manifold_max_jacobi_error<1e-7);
%! branches = study.manifolds;
%! assert(unique([branches([branches.gate]>0).gate]),[1,2]);
%! for branch = branches
%!   row = 1+round(300*branch.phase);
%!   assert(norm(branch.state(1,:)-study.halo.states(row,:)),1e-5,1e-13);
%!   assert(sign(branch.t(end)),2*strcmp(branch.direction,'unstable')-1);
%!   if (branch.gate>0)
%!     assert(branch.state(end,:),branch.section_state);
%!     assert(branch.section_state(1),study.gates(branch.gate),1e-10);
%!   else
%!     assert(isempty(branch.section_state));
%!     assert(abs(branch.t(end)),6.5);
%!   endif
%! endfor

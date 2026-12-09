function report = analyze_conservation(result, scales)
  if (nargin < 2), scales = struct(); endif
  report = struct();
  values = result.invariants;
  for key = {'energy','angular_momentum','linear_momentum','jacobi'}
    field = key{1};
    series = values.(field);
    if (isempty(series)), continue; endif
    absolute = sqrt(sum((series-series(1,:)).^2,2));
    reference = norm(series(1,:));
    if (reference <= 1e-12*max(1,max(abs(series(:))))), reference = []; endif
    if (isfield(scales, field))
      reference = scales.(field);
      validateattributes(reference,{'numeric'},{'scalar','real','finite','positive'});
    endif
    relative = [];
    if (! isempty(reference)), relative = absolute/reference; endif
    report.(field) = struct('absolute',absolute,'relative',relative,'scale',reference, ...
                            'max_absolute',max(absolute));
  endfor
  if (! isempty(values.center_of_mass))
    expected = values.center_of_mass(1,:) + (result.t-result.t(1))* ...
               (values.linear_momentum(1,:)/sum(result.metadata.system.masses));
    report.center_of_mass_error = sqrt(sum((values.center_of_mass-expected).^2,2));
  endif
endfunction

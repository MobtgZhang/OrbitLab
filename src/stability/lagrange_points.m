function [points, spectrum] = lagrange_points(mass_ratio)
  validateattributes(mass_ratio,{'numeric'},{'scalar','real','finite','>',0,'<=',0.5});
  first = -mass_ratio;
  second = 1-mass_ratio;
  axis_force = @(position) position-(1-mass_ratio)*sign(position-first)/(position-first)^2 ...
                                  -mass_ratio*sign(position-second)/(position-second)^2;
  offset = min(1e-8, mass_ratio^(1/3)/100);
  points = [fzero(axis_force,[first+offset,second-offset]),0,0;
            fzero(axis_force,[second+offset,2]),0,0;
            fzero(axis_force,[-2,first-offset]),0,0;
            0.5-mass_ratio,sqrt(3)/2,0;
            0.5-mass_ratio,-sqrt(3)/2,0];
  spectrum = zeros(5,6);
  for index = 1:5
    [~, matrix] = cr3bp(0,[points(index,:).';zeros(3,1)],mass_ratio);
    spectrum(index,:) = eig(matrix).';
  endfor
endfunction

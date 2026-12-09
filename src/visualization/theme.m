function palette = theme(name)
  if (nargin == 0), name = 'light'; endif
  switch name
    case 'dark'
      palette = struct('background',[11,20,36]/255,'ink',[223,233,243]/255,'grid',[32,51,77]/255, ...
                       'colors',[101,217,210;234,180,93;164,140,225;114,173,235;245,128,140; ...
                                 143,209,140;250,219,147;216,155,224]/255);
    case 'light'
      palette = struct('background',[1,1,1],'ink',[24,37,58]/255,'grid',[212,223,231]/255, ...
                       'colors',[0,103,110;181,99,0;106,65,171;38,101,183;177,47,77; ...
                                 45,124,62;126,99,0;156,61,148]/255);
    otherwise
      error('OrbitLab:UnknownTheme','Unknown theme: %s',name);
  endswitch
endfunction

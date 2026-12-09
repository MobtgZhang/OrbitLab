function data = read_ephemeris(path)
  text = fileread(path);
  if (strfind(text,'$$SOE'))
    if (isempty(regexp(text,'Output units\s*:\s*KM-S','once')) || ...
        isempty(regexp(text,'Reference frame\s*:\s*Ecliptic of J2000','once')) || ...
        isempty(regexp(text,'Center body name\s*:\s*Sun \(10\)','once')) || ...
        isempty(regexp(text,'JDTDB','once')) || isempty(regexp(text,'Output type\s*:\s*GEOMETRIC','once')))
      error('OrbitLab:InvalidEphemeris','Expected geometric Sun-centered J2000 ecliptic KM-S vectors in TDB');
    endif
    body = regexp(text,'\$\$SOE\s*([\s\S]*?)\$\$EOE','tokens','once');
    if (isempty(body)), error('OrbitLab:InvalidEphemeris','Missing Horizons table terminator'); endif
    values = textscan(body{1},'%f%*s%f%f%f%f%f%f%*[^\n]', 'Delimiter',',','CollectOutput',true);
    data = values{1};
  else
    prefix = 'jd_tdb,x_km,y_km,z_km,vx_km_s,vy_km_s,vz_km_s';
    if (! strncmp(text,prefix,numel(prefix)))
      error('OrbitLab:InvalidEphemeris','Expected a Horizons vector response or OrbitLab CSV');
    endif
    data = dlmread(path,',',1,0);
  endif
  if (isempty(data) || columns(data)!=7 || any(! isfinite(data(:))) || any(diff(data(:,1))<=0))
    error('OrbitLab:InvalidEphemeris','State vectors must have increasing finite JD TDB epochs');
  endif
endfunction

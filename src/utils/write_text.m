function write_text(path,text)
  [file,message] = fopen(path,'w','native','UTF-8');
  if (file<0), error('OrbitLab:OutputError','%s: %s',path,message); endif
  cleanup = onCleanup(@() fclose(file));
  if (fputs(file,text)<0), error('OrbitLab:OutputError','Could not write %s',path); endif
endfunction

function run_tests()
  if (exist('lab_catalog','file')!=2), startup; endif
  directories = {'unit','integration','regression'};
  failures = 0;
  executed = 0;
  for directory = directories
    suite = fullfile(orbitlab_root(),'tests',directory{1});
    files = dir(fullfile(suite,'test_*.m'));
    for item = files.'
      test_path = fullfile(item.folder,item.name);
      [passed,total,xfail,unused,skipped,runtime_skipped,regressions] = test(test_path,'quiet');
      fprintf('%-15s %-32s %d/%d\n',directory{1},item.name,passed,total);
      executed += total;
      failures += total-passed;
      if (passed != total), test(test_path,'verbose',stdout); endif
    endfor
  endfor
  if (executed == 0 || failures > 0)
    error('OrbitLab:TestsFailed','%d failures across %d tests',failures,executed);
  endif
  fprintf('Passed %d tests\n',executed);
endfunction

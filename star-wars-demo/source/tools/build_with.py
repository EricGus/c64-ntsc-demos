import sys,importlib.util; sys.path.insert(0,'.'); import build
sp=importlib.util.spec_from_file_location('p',sys.argv[1]); m=importlib.util.module_from_spec(sp); sp.loader.exec_module(m)
build.build(sys.argv[2],{k:v for k,v in m.P.items()})

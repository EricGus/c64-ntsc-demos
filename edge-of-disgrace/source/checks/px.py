import subprocess,sys
def img(f):
    w,h=[int(x) for x in subprocess.run(['ffprobe','-v','error','-show_entries','stream=width,height','-of','csv=p=0',f],capture_output=True,text=True).stdout.strip().split(',')]
    d=subprocess.run(['ffmpeg','-loglevel','error','-i',f,'-f','rawvideo','-pix_fmt','rgb24','-'],capture_output=True).stdout
    return w,h,[[d[(y*w+x)*3:(y*w+x)*3+3] for x in range(w)] for y in range(h)]

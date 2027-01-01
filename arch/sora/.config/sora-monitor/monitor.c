#include <gtk/gtk.h>
#include <gtk-layer-shell.h>
#include <math.h>
#include <stdio.h>
#include <unistd.h>
#include <stdarg.h>
#define W 346
#define FRAME 682
#define H 958
#define N 61
#define WHITE 0xedf6ff
#define MUTED 0xa1b3d0
#define BLUE 0x99ceef
#define LILAC 0xb5b9f5
#define ICE 0x94dcd9
#define ROSE 0xff9fae
static char *capacity_path,*power_path,*status_path,*online_path;
static void find_power(void){
    const char *root="/sys/class/power_supply";
    GDir *dir=g_dir_open(root,0,NULL);
    if(dir){
        const char *dev;
        while((dev=g_dir_read_name(dir))){
            g_autofree char *path=g_build_filename(root,dev,"type",NULL);
            g_autofree char *type=NULL;
            if(!g_file_get_contents(path,&type,NULL,NULL))continue;
            if(!capacity_path && g_str_has_prefix(type,"Battery")){
                capacity_path=g_build_filename(root,dev,"capacity",NULL);
                power_path=g_build_filename(root,dev,"power_now",NULL);
                status_path=g_build_filename(root,dev,"status",NULL);
            }
            if(!online_path && g_str_has_prefix(type,"Mains"))
                online_path=g_build_filename(root,dev,"online",NULL);
        }
        g_dir_close(dir);
    }
}
static double hist[3][N],totalmem,avail,charge,watts,temp;
static int samples,online,threads;
static char state[40],zone[128];
static unsigned long long lastbusy,lasttotal;
static cairo_t *c;

static double number(const char *path){
    FILE *f=fopen(path,"r"); double v=-1;
    if(f){if(fscanf(f,"%lf",&v)!=1)v=-1;fclose(f);}
    return v;
}
static void readstats(void){
    unsigned long long u,n,s,i,w,h,q,t;
    FILE *f=fopen("/proc/stat","r");
    if(!f)return;
    int ok=fscanf(f,"cpu %llu %llu %llu %llu %llu %llu %llu %llu",&u,&n,&s,&i,&w,&h,&q,&t);
    fclose(f); if(ok!=8)return;
    unsigned long long busy=u+n+s+h+q+t,all=busy+i+w;
    double cpu=all>lasttotal?100.0*(busy-lastbusy)/(all-lasttotal):0;
    int first=!lasttotal; lasttotal=all;lastbusy=busy;
    f=fopen("/proc/meminfo","r");char line[256];
    if(f){
        while(fgets(line,sizeof line,f)){
            double v;
            if(sscanf(line,"MemTotal: %lf",&v)==1)totalmem=v/1048576;
            if(sscanf(line,"MemAvailable: %lf",&v)==1)avail=v/1048576;
        }fclose(f);
    }
    temp=number(zone)/1000;
    online=online_path && number(online_path)==1;
    charge=capacity_path?number(capacity_path):-1;watts=power_path?number(power_path)/1e6:0;
    f=status_path?fopen(status_path,"r"):NULL;state[0]=0;
    if(f){if(fgets(state,sizeof state,f))state[strcspn(state,"\n")]=0;fclose(f);}
    if(first)return;
    for(int j=0;j<3;j++)memmove(hist[j],hist[j]+1,(N-1)*sizeof(double));
    hist[0][N-1]=cpu;
    hist[1][N-1]=totalmem?100*(1-avail/totalmem):0;
    hist[2][N-1]=MAX(0,watts);
    if(samples<N)samples++;
}
static void ink(int rgb,double a){
    cairo_set_source_rgba(c,(rgb>>16)/255.,((rgb>>8)&255)/255.,(rgb&255)/255.,a);
}
static void box(double x,double y,double w,double h,double r){
    cairo_new_sub_path(c);
    cairo_arc(c,x+w-r,y+r,r,-M_PI_2,0);cairo_arc(c,x+w-r,y+h-r,r,0,M_PI_2);
    cairo_arc(c,x+r,y+h-r,r,M_PI_2,M_PI);cairo_arc(c,x+r,y+r,r,M_PI,3*M_PI_2);
    cairo_close_path(c);
}
static void line(double x,double y,double X,double Y,double width){
    cairo_set_line_width(c,width);cairo_move_to(c,x,y);cairo_line_to(c,X,Y);cairo_stroke(c);
}
static void label(int x,int y,int size,int color,int bold,const char *fmt,...){
    char str[160];va_list ap;va_start(ap,fmt);vsnprintf(str,sizeof str,fmt,ap);va_end(ap);
    cairo_select_font_face(c,"IosevkaTerm Nerd Font Mono",0,bold);
    cairo_set_font_size(c,size);ink(color,1);
    cairo_text_extents_t e;cairo_text_extents(c,str,&e);
    cairo_move_to(c,x<0?W+x-e.x_advance:x,y);cairo_show_text(c,str);
}
static void dot(double x,double y,double r){
    cairo_arc(c,x,y,r,0,2*M_PI);cairo_fill(c);
}
static void plot(int j,int y,int color){
    double low=0,high=100;
    if(j==1){low=100;high=0;}
    if(j==2)high=10;
    for(int i=N-samples;i<N;i++){
        if(j==1){low=MIN(low,hist[j][i]);high=MAX(high,hist[j][i]);}
        if(j==2)high=MAX(high,ceil(hist[j][i]/5)*5);
    }
    if(j==1){low=MAX(0,floor(low-1));high=MIN(100,ceil(high+1));}
    ink(MUTED,.115);
    for(int i=0;i<=4;i++)line(26+(W-52)*i/4.0,y,26+(W-52)*i/4.0,y+44,1);
    for(int i=0;i<3;i++)line(26,y+.5+i*22,W-26,y+.5+i*22,1);
    double end=y+44;
    for(int i=N-samples;i<N;i++){
        double x=26+((W-52.0)/(N-1))*i;
        end=y+43-42*CLAMP((hist[j][i]-low)/(high-low),0,1);
        if(j==0){
            ink(color,.42+.58*i/(N-1));line(x,y+44,x,end,2.6);
        }else if(i==N-samples)cairo_move_to(c,x,end);
        else cairo_line_to(c,x,end);
    }
    if(j && samples>1){
        ink(color,.98);cairo_set_line_width(c,1.8);cairo_stroke_preserve(c);
        cairo_line_to(c,W-26,y+45);cairo_line_to(c,26+((W-52.0)/(N-1))*(N-samples),y+45);cairo_close_path(c);
        cairo_pattern_t *p=cairo_pattern_create_linear(0,y,0,y+45);
        for(int i=0;i<2;i++)cairo_pattern_add_color_stop_rgba(p,i,(color>>16)/255.,((color>>8)&255)/255.,(color&255)/255.,i?.01:.32);
        cairo_set_source(c,p);cairo_fill(c);cairo_pattern_destroy(p);
    }
    cairo_new_path(c);ink(color,.19);dot(W-26,end,6);ink(color,1);dot(W-26,end,2.7);
}
// Cache a softened version of the Sora wallpaper at 1/8 display resolution.
static GdkPixbuf *backdrop;
static void render(void){
    cairo_set_operator(c,CAIRO_OPERATOR_SOURCE);ink(0,0);cairo_paint(c);
    cairo_set_operator(c,CAIRO_OPERATOR_OVER);cairo_set_line_cap(c,CAIRO_LINE_CAP_ROUND);
    if(backdrop){
        cairo_save(c);
        box(1,1,FRAME-2,H-2,18);cairo_clip(c);
        cairo_translate(c,-40,-40);
        cairo_scale(c,8,8);
        gdk_cairo_set_source_pixbuf(c,backdrop,0,0);
        cairo_pattern_set_filter(cairo_get_source(c),CAIRO_FILTER_BILINEAR);
        cairo_paint_with_alpha(c,.50);
        cairo_restore(c);
    }
    cairo_save(c);
    box(1,1,FRAME-2,H-2,18);cairo_clip(c);
    ink(0x05060f,.58);cairo_rectangle(c,W,0,FRAME-W,H);cairo_fill(c);
    ink(BLUE,.48);line(W,0,W,H,1);
    cairo_restore(c);
    box(1,1,FRAME-2,H-2,18);ink(0x91b9da,.82);cairo_set_line_width(c,2);cairo_stroke(c);
    cairo_translate(c,0,428);
    ink(BLUE,1);cairo_set_line_width(c,2);cairo_move_to(c,23,32);cairo_rel_line_to(c,6,0);
    cairo_rel_line_to(c,4,-10);cairo_rel_line_to(c,6,18);cairo_rel_line_to(c,4,-8);cairo_rel_line_to(c,6,0);cairo_stroke(c);
    label(61,37,16,WHITE,1,"S Y S T E M");label(-24,36,13,MUTED,0,"60 s     LIVE");
    ink(ICE,1);dot(W-70,31,3);
    int bat=charge<=20&&!online?ROSE:ICE;
    for(int j=0;j<3;j++){
        int top=58+j*153,col=j==0?BLUE:j==1?LILAC:bat;
        ink(MUTED,.17);line(24,top+.5,W-24,top+.5,1);
        label(24,top+31,16,col,1,"%s",j==0?"CPU":j==1?"RAM":"BATTERY");
        double value=j==2?charge:hist[j][N-1];
        if(j==2 && charge<0)continue;
        label(23,top+72,40,WHITE,1,"%.0f%%",value);
        if(!j){
            label(-24,top+31,14,MUTED,0,"%d threads",threads);
            if(temp>0)label(-24,top+68,20,col,0,"%.0f °C",temp);
        }else if(j==1){
            label(-24,top+31,14,MUTED,0,"%.1f GiB available",avail);
            label(-24,top+68,18,col,0,"%.1f / %.1f GiB",totalmem-avail,totalmem);
        }else{
            label(-24,top+31,14,MUTED,0,"%s%s",online?"AC  /  ":"",state);
            for(int k=0;k<10;k++){
                ink(col,k*10<charge?1:.18);
                box(101+6*k,top+56,4,13,1.2);cairo_fill(c);
            }
            label(-24,top+68,18,col,0,"%.1f W",MAX(0,watts));
        }
        plot(j,top+85,col);
    }
}
static gboolean draw(GtkWidget *win,cairo_t *ctx,gpointer data){c=ctx;render();return FALSE;}
static gboolean tick(gpointer win){readstats();gtk_widget_queue_draw(win);return TRUE;}
int main(int argc,char **argv){
    backdrop=gdk_pixbuf_new_from_file_at_scale("/usr/share/sddm/themes/sora-minimal/sora.png",240,135,FALSE,NULL);
    find_power();
    threads=sysconf(_SC_NPROCESSORS_ONLN);
    for(int i=0;i<64;i++){
        char type[64];snprintf(zone,sizeof zone,"/sys/class/thermal/thermal_zone%d/type",i);
        FILE *f=fopen(zone,"r");if(!f)continue;
        int match=fscanf(f,"%63s",type)==1&&!strcmp(type,"x86_pkg_temp");fclose(f);
        if(match){strcpy(strrchr(zone,'/')+1,"temp");break;}
    }
    readstats();
    if(argc==3&&!strcmp(argv[1],"--preview")){
        for(int i=0;i<N;i++){g_usleep(100000);readstats();}
        cairo_surface_t *s=cairo_image_surface_create(CAIRO_FORMAT_ARGB32,FRAME,H);
        c=cairo_create(s);render();return cairo_surface_write_to_png(s,argv[2]);
    }
    gtk_init(&argc,&argv);
    GtkWidget *win=gtk_window_new(GTK_WINDOW_TOPLEVEL);
    gtk_widget_set_visual(win,gdk_screen_get_rgba_visual(gtk_widget_get_screen(win)));
    gtk_widget_set_app_paintable(win,TRUE);
    gtk_layer_init_for_window(GTK_WINDOW(win));
    gtk_layer_set_namespace(GTK_WINDOW(win),"sora-monitor");
    gtk_layer_set_layer(GTK_WINDOW(win),GTK_LAYER_SHELL_LAYER_BOTTOM);
    gtk_layer_set_keyboard_mode(GTK_WINDOW(win),GTK_LAYER_SHELL_KEYBOARD_MODE_NONE);
    gtk_layer_set_anchor(GTK_WINDOW(win),GTK_LAYER_SHELL_EDGE_LEFT,TRUE);
    gtk_layer_set_margin(GTK_WINDOW(win),GTK_LAYER_SHELL_EDGE_LEFT,40);
    gtk_layer_set_anchor(GTK_WINDOW(win),GTK_LAYER_SHELL_EDGE_TOP,TRUE);
    gtk_layer_set_margin(GTK_WINDOW(win),GTK_LAYER_SHELL_EDGE_TOP,40);
    gtk_widget_set_size_request(win,FRAME,H);
    g_signal_connect(win,"draw",G_CALLBACK(draw),NULL);
    gtk_widget_realize(win);
    cairo_region_t *empty=cairo_region_create();
    gdk_window_input_shape_combine_region(gtk_widget_get_window(win),empty,0,0);
    cairo_region_destroy(empty);
    g_usleep(160000);readstats();gtk_widget_show_all(win);
    g_timeout_add_seconds(1,tick,win);gtk_main();return 0;
}

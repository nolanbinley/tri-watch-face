package main
// Step 1 of the Garmin login for an account with two-step verification. See CLAUDE.md.
// Worked once, on 2026-12-29. Reads GARMIN_USERNAME and GARMIN_PASSWORD, never prints them.
// Run it in an empty private folder: it saves Garmin's pages there (1.html, 2.html, 3.html).
// It signs in, prints WAITING, and holds the session open for about an hour.
// When req.json appears in that folder it sends that form, saves the answer as 3.html and prints DONE.
// Signs in once, keeps the session open, then sends one follow-up form described in req.json.
import ("encoding/json";"fmt";"io";"net/http";"net/http/cookiejar";"net/url";"os";"regexp";"strings";"time")
const u=`https://sso.garmin.com/sso/signin?service=https%3A%2F%2Fsso.garmin.com%2Fsso%2Fembed&clientId=ConnectIqSdkManager`
var c *http.Client
func do(m,to,ref string,f url.Values,out string)(string){
 var b io.Reader; if f!=nil{b=strings.NewReader(f.Encode())}
 r,_:=http.NewRequest(m,to,b)
 if f!=nil{r.Header.Set("content-type","application/x-www-form-urlencoded");r.Header.Set("origin","https://sso.garmin.com")}
 if ref!=""{r.Header.Set("referer",ref)}
 p,e:=c.Do(r); if e!=nil{fmt.Println("network error");os.Exit(1)}
 defer p.Body.Close(); x,_:=io.ReadAll(p.Body)
 fmt.Println(out,p.StatusCode,p.Request.URL.Path)
 os.WriteFile(out,x,0600); os.WriteFile(out+".url",[]byte(p.Request.URL.String()),0600); return string(x)}
func main(){
 j,_:=cookiejar.New(nil); c=&http.Client{Jar:j,Timeout:40*time.Second}
 h:=do("GET",u,"",nil,"1.html")
 f:=url.Values{}
 for _,t:=range regexp.MustCompile(`(?s)<input[^>]*>`).FindAllString(h[strings.Index(h,`id="login-form"`):],-1){
  n:=regexp.MustCompile(`name="([^"]*)"`).FindStringSubmatch(t); v:=regexp.MustCompile(`value="([^"]*)"`).FindStringSubmatch(t)
  if n!=nil{ s:="";if v!=nil{s=v[1]}; f.Set(n[1],s)}}
 f.Set("username",os.Getenv("GARMIN_USERNAME")); f.Set("password",os.Getenv("GARMIN_PASSWORD"))
 do("POST",u,u,f,"2.html"); fmt.Println("WAITING")
 for i:=0;i<3400;i++{ time.Sleep(time.Second)
  b,e:=os.ReadFile("req.json"); if e!=nil{continue}
  os.Remove("req.json"); var q struct{URL,Referer string;Form map[string]string}
  if json.Unmarshal(b,&q)!=nil{fmt.Println("bad req");continue}
  g:=url.Values{}; for k,v:=range q.Form{g.Set(k,v)}
  do("POST",q.URL,q.Referer,g,"3.html"); fmt.Println("DONE")}}

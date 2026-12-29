package main
// Step 2: swaps the one-time ticket in ../3.html for a login token and stores it where
// connect-iq-sdk-manager-cli looks. It uses that tool's internal packages, so copy this
// folder into a writable copy of the tool's source as cmd/ticketlogin and build it there.
import ("context";"fmt";"os";"regexp"
 "github.com/lindell/connect-iq-sdk-manager-cli/internal/client"
 "github.com/lindell/connect-iq-sdk-manager-cli/internal/storage")
func main(){
 a,_:=os.ReadFile("../3.html.url");b,_:=os.ReadFile("../3.html")
 m:=regexp.MustCompile(`ST-[A-Za-z0-9-]+`).FindString(string(a)+" "+string(b))
 if m==""{fmt.Println("no ticket found");os.Exit(1)}
 t,e:=client.ExchangeTicket(context.Background(),m,"https://sso.garmin.com/sso/embed")
 if e!=nil{fmt.Println("exchange failed:",e);os.Exit(1)}
 if e=storage.NewStore().StoreToken(t);e!=nil{fmt.Println(e);os.Exit(1)}
 fmt.Println("logged in")}

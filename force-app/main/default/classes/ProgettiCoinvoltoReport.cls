/* Alberto: 07.11.2011
 * Classe per la ricerca dei Progetti in cui l'utente risulta essere coinvolto */
public class ProgettiCoinvoltoReport {

    public Boolean    rendered {get;set;}
    public String     titolo {get;set;}
    public String     sottoTitolo {get;set;}
    public Integer    cont {get;set;}
    public List<customPRG> listCustomPRG {get;set;}
    
    public ProgettiCoinvoltoReport () {
        
        User currUserName = [Select name from User where id=:UserInfo.getUserId()];
        titolo = 'Utente: '+currUserName.name; 
        
        Map<Id,Z_Team_Azione__c> mapTaz = new Map<id,Z_Team_Azione__c>([Select Z_Progetto__c, Z_Utente__c, Z_Ruolo_Venditore__c from Z_Team_Azione__c where Z_Utente__c = :UserInfo.getUserId()]); 
        if(mapTaz.IsEmpty()) {    
            rendered = false;      
            ApexPages.addMessage( new ApexPages.Message(ApexPages.Severity.Warning, 'Nessun progetto in cui si è coinvolti.'));
        } else {
        
            Map<id,id> mapIdPrgIdTAz = new Map<id,id>();
            for(Z_Team_Azione__c ta : mapTaz.Values())
                mapIdPrgIdTAz.put(ta.Z_Progetto__c,ta.Id);
            
            List<Z_Progetto__c> lPrg = [Select Name, Z_ID_Opportunit__c, OwnerId, Z_Account__c, Z_citta__c, Z_Completamento_Lavoro__c, Z_ID_Cliente__c,  
                                     Z_Nazione__c, Z_Provincia__c, Z_Stato_dell_Opportunit__c, Z_Tipo_di_Opportunita__c, Z_Totale_Potenziale_Gruppo__c, 
                                     Z_Totale_Risultati__c from Z_Progetto__c where Id IN :mapIdPrgIdTAz.KeySet() and Z_Stato_dell_Opportunit__c != :Cost.PROGETTO_STATO_CHIUSO order by createdDate DESC];
            
            cont = 0;
            rendered = true;
            listCustomPRG = new List<customPRG>();
            for(Z_Progetto__c prg : lPrg) {
                cont ++;
                if(cont == 1001) {
                    //rendered = true;
                    ApexPages.addMessage( new ApexPages.Message(ApexPages.Severity.Warning, 'Avete superato la soglia massima di 1000 progetti visualizzabili non chiusi in cui si è coinvolti, per ulteriori informazioni contattare l\'amministratore.'));
                    break;
                }
                listCustomPRG.add(New customPRG(prg,mapTaz.get(mapIdPrgIdTAz.get(prg.Id))));
            }
            sottoTitolo = 'Elenco di ' + cont + ' Progetti non chiusi in cui l\'utente è coinvolto';
        } 
           
    }       
    
    public class customPRG {
    
        public Z_Progetto__c       prg {get;set;}
        public Z_Team_Azione__c    tAz {get;set;}

        public customPRG (Z_Progetto__c p, Z_Team_Azione__c t) {        
            prg = p;
            tAz = t;
        }
    }
    
    public PageReference redirectPRG () {
        String idPRG = ApexPages.currentPage().getParameters().get('idPRG');
        PageReference page = new PageReference('/'+idPRG);
        page.setRedirect(true);
        return page;
    }

    
}
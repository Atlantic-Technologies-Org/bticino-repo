/**
*   Autore:         Roberto Dell'Acqua  
*   Data creazione: 11/05/2015
*   Descrizione:    Controllore Stampa Pagina Pdf Scheda Chiusura Accordo Studio
*   Modifica:        
*                   
**/
public class AccordiStudio_StampaSkChiusura {
    public String                   acstID {get;set;}
    public String                   dtgg {get;set;} 
    public String                   dtAs {get;set;}
    public String                   dtsp {get;set;}
    public String                   annoAS {get;set;}
    public String                   percAS {get;set;}
    public String                   indLav {get;set;}
    public String                   dtInvioOff {get;set;} 
    public String                   streetCli {get;set;} 
    public String                   locaCli {get;set;}
    public String                   CorMaxEr {get;set;}
    public Z_Accordo_Studio__c      acst {get; set;}
    public AccStu                   accStu {get; set;}
    public Account                  acc {get; set;}
    public list <Z_Clienti_Coinvolti__c>    laclco {get; set;}
/*Dario Buitta 2023-09-19 Pulizia
    public list <Z_Risultati__c>            laris  {get; set;}
    public list <risLavoro>                 rl {get; set;}*/
    
    

    public AccordiStudio_StampaSkChiusura() {
        acstID = ApexPages.CurrentPage().GetParameters().get('idacst');
        acst   = [Select Z_Studio__c, Name, Z_Percentuale_std__c, Z_Percentuale_Pers__c,
                         Z_Corr_Max_Er__c, Z_Potenziale_Gruppo__c, Z_Valore_Accordo__c,
                         Z_Data_Accordo__c, Z_AS_DtScPrev__c,Z_Totale_Risultati_Bticino__c,
                         Z_Valore_Accordo_Effettivo__c, Z_Progetto__r.Name,Z_Progetto__r.Id, 
                         z_Progetto__r.Z_ID_Opportunit__c, z_Progetto__r.Z_Indirizzo__c,
                         z_Progetto__r.Z_citta__c, z_Progetto__r.Z_Provincia__c, 
                         z_Progetto__r.Z_CAP__c, z_Progetto__r.Z_Nazione__c, Z_Stato__c
                  From Z_Accordo_Studio__c
                  where Id = :acstID];
        
        // Istanzio class Risultati Lavoro
        //rl = new List <risLavoro>();  /*Dario Buitta 2023-09-19 Pulizia
        
        // Istanzio class Accordo Studio
        accStu = new  accStu(acst);
        
        if(acst.Z_Stato__c == cost.AS_STATO_APPROVATO ) {         
                  
            //Carico i dati dei clienti coinvolti
            loadCliCoinv(acst.Z_Progetto__r.Id);

            /*Dario Buitta 2023-09-19 Pulizia
            //Carico i dati di risultato del lavoro
            loadRisLav(acst.Z_Progetto__r.Id);    */
                              
            //z_Progetto__r.Z_CAP__c
            date myDate = date.today();
            
            // Data Accordo
            dtgg   = myDate.format();
            annoAS = string.Valueof(acst.Z_Data_Accordo__c.Year());
            dtAS   = string.Valueof(acst.Z_Data_Accordo__c.format());
            
            // Data Prevista Scadenza
            dtsp   = string.Valueof(acst.Z_AS_DtScPrev__c.format());
            
            // Indirizzo Lavoro
            indLav = acst.z_Progetto__r.Z_Indirizzo__c + ' - ';
            
            // Imposto La percentuale utilizzata 
            percAS = acst.Z_Percentuale_std__c=='0'?string.ValueOf(acst.Z_Percentuale_Pers__c):acst.Z_Percentuale_std__c;
            
            // Imposto il Corrispettivo Massimo Erogabile
            CorMaxEr = acst.Z_Corr_Max_Er__c.toPlainString();
            
            dtInvioOff = String.valueOf(myDate);
            acc = [Select Id, Name, BillingStreet, ADSF__HouseNumber__c, BillingCity,
                          BillingState, BillingPostalCode
                     From Account Where Id = :acst.Z_Studio__c];
            
            streetCli = acc.BillingStreet + ', ' + acc.ADSF__HouseNumber__c ;
            locaCli    = acc.BillingCity + ' ' + acc.BillingPostalCode + ' (' + acc.BillingState + ')';      
        } // if(acst.Z_Stato__c == 'Approvato')
    }
    
    public void loadCliCoinv( Id idLav) {
        // Roberto 07/04/2017 per dismissione campo referente e mansione contatto
        // laclco = [Select Z_Mansione_Contatto__c, Z_Region__c,
        //                   Z_Ruolo_Cliente__c, Z_Account__r.Name,
        //                   Z_Utente__r.Name, Z_Referente__r.Name
        //              from Z_Clienti_Coinvolti__c
        //             where Z_Progetto__c = :idLav];
                      
		laclco = [Select  Z_Region__c,
                          Z_Ruolo_Cliente__c, Z_Account__r.Name,
                          Z_Utente__r.Name
                     from Z_Clienti_Coinvolti__c
                    where Z_Progetto__c = :idLav];                      
    }

    /*Dario Buitta 2023-09-19 Pulizia
    public void loadRisLav( Id idLav) {
        
        laris = [Select  Z_Data_di_Inserimento__c, Z_SquadraID__r.Name, 
                          Z_Concorrente__r.Name, 
                          Z_Fatturato_Target__c,Z_Fatturato_Effettivo__c,
                          Z_ID_Trattativa__c,Inserito_da__c
                     from Z_Risultati__c
                    where Z_Progetto__c = :idLav 
                      and Z_Concorrente__r.Name = :cost.ConcorrenteBT ];
                      
        if (!laris.isEmpty()) {
    
            for (Z_Risultati__c rs :laris)  {
                rl.Add(new risLavoro(rs));
            }
                             
        }          
    }
    
    class risLavoro  {
        
        public Z_Risultati__c risLav {get;set;}
            public String         dtins  {get{
            return risLav.Z_Data_di_Inserimento__c <> null ? risLav.Z_Data_di_Inserimento__c.format() : '';} }
            
            public String risEff {get{ return rislav.Z_Fatturato_Effettivo__c <> null && 
            	                              rislav.Z_Fatturato_Effettivo__c <> 0   ? 
            	                              StringUtilities.formatDecimali(2, (double)rislav.Z_Fatturato_Effettivo__c) : '';}}
            public String risTar {get{ return rislav.Z_Fatturato_Target__c <> null && 
            	                              rislav.Z_Fatturato_Target__c <> 0 ? 
            	                              StringUtilities.formatDecimali(2, (double)rislav.Z_Fatturato_Target__c) : '';}}
            
        public risLavoro (Z_Risultati__c risLav) {
            this.risLav = risLav;   
        }
    }*/
    
    class AccStu {
        public Z_Accordo_Studio__c accStudio {get;set;}
    
        public String   pStd {get{ return accStudio.Z_Percentuale_std__c <> '0' ? accStudio.Z_Percentuale_std__c : '';}} 
        public String   pPer {get{ return accStudio.Z_Percentuale_Pers__c <> null ? accStudio.Z_Percentuale_Pers__c.format() : '';}}
        public String   potGr {get{ return accStudio.Z_Potenziale_Gruppo__c.format();}}
        public String   valAcPot {get{ return accStudio.Z_Valore_Accordo__c.format();}}
        public String   risBt {get{ return accStudio.Z_Totale_Risultati_Bticino__c <> null && accStudio.Z_Totale_Risultati_Bticino__c <> 0 ? accStudio.Z_Totale_Risultati_Bticino__c.format() : '';}}
        public String   ValAcEff {get{ return accStudio.Z_Valore_Accordo_Effettivo__c <> null && accStudio.Z_Valore_Accordo_Effettivo__c <> 0 ? accStudio.Z_Valore_Accordo_Effettivo__c.format() : '' ;}}
        public String   corMaxEr {get{ return accStudio.Z_Corr_Max_Er__c <> null && accStudio.Z_Corr_Max_Er__c <> 0 ? accStudio.Z_Corr_Max_Er__c.format() : '';}}
        
        public AccStu (Z_Accordo_Studio__c accStudio) {
            this.accStudio = accStudio;         
        }
    }
}
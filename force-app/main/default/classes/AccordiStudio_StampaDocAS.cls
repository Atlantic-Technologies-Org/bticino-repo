/**
*	Autore:			Roberto Dell'Acqua	
*	Data creazione: 29/09/2014
*	Descrizione:	Controllore Stampa Pagina Pdf Accordo Studio
*	Modifica:		 
*					
**/
public class AccordiStudio_StampaDocAS {
	public String                acstID {get;set;}
    public String                dtgg {get;set;} 
    public String				 dtAs {get;set;}
    public String				 dtsp {get;set;}
    public String 				 annoAS {get;set;}
    public String 				 percAS {get;set;}
    public String			     indLav {get;set;}
    public String                dtInvioOff {get;set;} 
    public String                ragSocCli {get;set;}
    public String                streetCli {get;set;} 
    public String                locaCli {get;set;}
    public String                codServizio {get;set;}
    public String                descrPrd {get;set;}
    public String                tipoPagamento {get;set;}
    public String                CorMaxEr {get;set;}
    public Boolean               visibleDettPagam {get;set;}
    public String                visibile {get;set;}
    public String                testoVariabile1 {get;set;}
    public Z_Accordo_Studio__c   acst {get; set;}
    public Account				 acc {get; set;}
    

    public AccordiStudio_StampaDocAS() {
        acstID = ApexPages.CurrentPage().GetParameters().get('idacst');
        acst   = [Select Z_Studio__c, Name, Z_Percentuale_std__c, Z_Percentuale_Pers__c,Z_Corr_Max_Er__c,
        			   Z_Data_Accordo__c, Z_AS_DtScPrev__c,Z_Progetto__r.Name, z_Progetto__r.Z_ID_Opportunit__c,
        			   z_Progetto__r.Z_Indirizzo__c, z_Progetto__r.Z_citta__c, 
        			   z_Progetto__r.Z_Provincia__c, z_Progetto__r.Z_CAP__c,
        			   z_Progetto__r.Z_Nazione__c, Z_Stato__c
        		  From Z_Accordo_Studio__c
        		  where Id = :acstID];
        
        if(acst.Z_Stato__c == 'Approvato') {		  
        		  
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
}
/**
*	Autore:			Roberto Dell'Acqua	
*	Data creazione: 11/05/2015
*	Descrizione:	Controllore Anteprima Scheda Chiusura Accordo Studio
*	Modifica:		 
*					
**/
public class AccordiStudio_PreviewSkChiusura {
    public String     asID {get; set;}
    public String     prewDocAS {get; set;}
    public Z_Accordo_Studio__c acst {get; set;}

        
 public AccordiStudio_PreviewSkChiusura (ApexPages.standardcontroller stdcontroller){
    
    	system.debug('ACST - CLASSE AccordiStudio_PreviewSkChiusura' );
        asID = ApexPages.currentPage().getParameters().get('id');
        acst = [Select Z_Studio__c, Z_Percentuale_std__c, Z_Percentuale_Pers__c,
        			   Z_Data_Accordo__c, Z_Progetto__r.Name, Z_Stato__c, IsPrintable__c
               From Z_Accordo_Studio__c
               Where Id = :asID];

        if(!acst.IsPrintable__c) {
        	systemMessage.messageError('Accordo studio non disponibile per la stampa');
            prewDocAS = '';
        } else {
        	system.debug('ACST - CLASSE AccordoStudio_StampaSkChiusura' );
        	prewDocAS = '/apex/AccordiStudio_StampaSkChiusura?idacst='+acst.Id; 
        }
    }
       
    public Pagereference cancel() {
        Pagereference pageCS = new Pagereference('/' + acst.ID);
        return pageCS;
    }
}
/**
*   Autore:         Andrea Borsani
*   Data creazione: 30/08/2012
*   Descrizione:    Mostra il contenuto legato all'offerta e alla richiesta preventivo
*
**/
public class Offerta_ContentList {

	//11/02/2014:ABorsani:commentato per sostituzione con classe custom
    //public List<ContentVersion> listContTot     {get; set;}
    //public List<ContentVersion> listCont        {get; set;}
    //public List<Util_Content.CustContent> listCont		{get; set;}

	public List<Util_Content.CustConWrapper> listCont		{get; set;}
	
    public Offerta_ContentList(ApexPages.StandardController stdCtrl){
        
        Z_Offerta__c off = [select id   //,Z_Richiesta_Preventivo__c /*Dario Buitta 2023-09-07 Pulizia
                            from Z_Offerta__c 
                            where id=:stdCtrl.getId()];
        
        //11/02/2014:ABorsani: aggiunto campo PathOnClient
        //09/10/2014:ABorsani: aggiunto campo Z_UltimaVersione__c
        List<ContentVersion> listContTot = [Select Id, //Z_RichiestaPreventivo__c, /*Dario Buitta 2023-09-07 Pulizia
	                                                Z_Offerta__r.Name, Title, //Z_RichiestaPreventivo__r.Name, /*Dario Buitta 2023-09-07 Pulizia
	                                                CreatedDate,
        											LastModifiedDate, Owner.Name, FileType, VersionNumber, PathOnClient, Z_Offerta__c, Z_UltimaVersione__c 
						                    From ContentVersion
						                    where Z_Offerta__c=:off.Id //or /*Dario Buitta 2023-09-07 Pulizia
						                         //(Z_RichiestaPreventivo__c=:off.Z_Richiesta_Preventivo__c and Z_Offerta__c=null)  /*Dario Buitta 2023-09-07 Pulizia
						                    order by Z_Offerta__c NULLS FIRST, Z_Offerta__r.Name NULLS FIRST, Z_UltimaVersione__c Desc, createddate];  
        
        //listCont = new List<Util_Content.CustContent>();
        listCont = new List<Util_Content.CustConWrapper>();
        Util_Content.addContentVersions(listCont, listContTot);
        
        //
        ////11/02/2014:ABorsani:commentata versione precedente
        //// AFranzini - 05.12.2013: Non faccio vedere la prima versione nel caso di File Over 10m
        //listCont = new List<ContentVersion>();
        //if(listContTot.isEmpty()) {
        //    listCont = listContTot;
        //} else {
        //    for(ContentVersion cv : listContTot) {
        //        if(cv.Title.contains('File Over 10m')) {
        //            if(cv.VersionNumber != '1') {
        //                listCont.add(cv);
        //            }
        //        } else {
        //            listCont.add(cv);
        //        }
        //    }
        //}
 		//
 		
    }
    
}
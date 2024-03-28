/**
*	Autore:			Andrea Borsani
*	Data creazione: 21/10/2014
*	Descrizione:	Genera la fattura ODS
*	Edit:			EScudo, 18/01/2016: Mostro un avviso se ci sono righe non fatturabili e blocco la fatturazione
**/
public with sharing class FatturazioneODS {

	//public List<Z_RigaOrdineServizio__c> listROS	{get; set;}
	public List<custFattODS> listFattODS 			{get; set;}
	
	// 20/10/2015 -RB: Ordine di servizio
	public Z_OrdineServizio__c ods					{get;set;}
	public boolean ErroreNonFatt					{get;set;}
    public string Titolo							{get;set;} 
	PageReference retPage;
	public FatturazioneODS(ApexPages.StandardSetController stdCtrlSet)
	{
		try{
			ErroreNonFatt = false;
			retPage = stdCtrlSet.cancel();
			Titolo = label.FatturazioneODS_Titolo;
			listFattODS = new List<custFattODS>();
			List<Z_RigaOrdineServizio__c> aeId = (List<Z_RigaOrdineServizio__c>) stdCtrlSet.getSelected();
			 
			for(Z_RigaOrdineServizio__c ros: [select id, Z_RichiestaFatturazione__c, Z_Prodotto__c, Z_Prezzo_di_Listino__c, Z_Articolo_non_fatturabile__c,
														Z_Ordine_di_servizio__c, Z_Importo__c, Z_Desc_Prodotto__c, Name, Z_ImportoFatturabile__c
											   from Z_RigaOrdineServizio__c
                                              where id IN:aeId]){
           		if(ros.Z_Articolo_non_fatturabile__c){
                    ErroreNonFatt = true;
                    break;
                }    
                else                                  
					listFattODS.add(new custFattODS(ros));
                                                  
            }                                      
			/* 
			listROS = [select id, Z_RichiestaFatturazione__c, Z_Prodotto__c, Z_Prezzo_di_Listino__c, 
								Z_Ordine_di_servizio__c, Z_Importo__c, Z_Desc_Prodotto__c, Name//, 
								//Importo_fatturato__c
								,Z_ImportoFatturabile__c
					   from Z_RigaOrdineServizio__c
					   where id in:stdCtrlSet.getSelected()];			
			*/
			//if(!listROS.is)
			
		}catch(Exception e){
			SystemMessage.messageError(SystemMessage.getWellFormedMessage(e));
		}
        if(ErroreNonFatt){
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.Warning, Label.FatturazioneODS_avviso_NonFatt));
        	Titolo = '';
        }
		// 20/10/2015 -RB:
		this.ods = [SELECT Z_Cliente__r.Z_Stato_Fatt__c, Z_CodiceFatturazione__c
			FROM Z_OrdineServizio__c 
			WHERE Id = :ApexPages.currentPage().getParameters().get('Id')];
		// end 
	}
	
	public PageReference salva(){
		
		Database.UpsertResult[] urList;
		Savepoint sp;
		boolean isError = false;
            try{
                
                List<Z_FatturaODS__c> listFattODSCreate = new List<Z_FatturaODS__c>();
                Z_FatturaODS__c tmpFatt;
                
                DateTime dtNow = DateTime.now();
                for(custFattODS cfODS: listFattODS){
                
                    tmpFatt = cfODS.fattOds;
                    if(!tmpFatt.Z_Acconto__c)
                        tmpFatt.Z_ImportoFattura__c = cfODS.rigaODS.Z_ImportoFatturabile__c;
                    else
                        if(tmpFatt.Z_ImportoFattura__c>=cfODS.rigaODS.Z_ImportoFatturabile__c)
                            tmpFatt.Z_ImportoFattura__c.addError('L\'importo deve essere inferiore all\'importo fatturabile');
                        else
                            if(tmpFatt.Z_ImportoFattura__c<0 || tmpFatt.Z_ImportoFattura__c==null)
                                tmpFatt.Z_ImportoFattura__c.addError('Specificare un importo positivo');
                    
                    tmpFatt.Z_DataRichiestaFattura__c = dtNow;		
                    listFattODSCreate.add(tmpFatt);
                }
                
                if(!listFattODSCreate.isEmpty()){
    
                    sp = Database.setSavepoint();
                    
                    urList = Database.upsert(listFattODSCreate, false);
                    //insert listFattODSCreate;
                    system.debug('$$$ urList '+urList);
                    isError = false;
                    String errorMsg;
                    
                    for(Database.UpsertResult ur: urList)
                        if(!ur.isSuccess()){	
                            isError= true;
                        
                            boolean isFirst = true;
                            Database.Error[] listErr = ur.getErrors();
                            
                            for(Database.Error err: listErr)
                                if(!isFirst)
                                    errorMsg += '; '+err.getMessage();
                                else{
                                    errorMsg = err.getMessage();
                                    isFirst = false;
                                }
                                
                            tmpFatt.Z_ImportoFattura__c.addError(errorMsg);
                        }
                    
                    
                    if(isError){
                        Database.rollback(sp);
                        sp = null;	
                    }
                }
                
            }catch(Exception e){
                
                isError = true;
                
                if(sp!=null)
                    Database.rollback(sp);
                SystemMessage.messageError(SystemMessage.getWellFormedMessage(e));
            }
            
            return (!isError?retPage:null);
	}
	
	public class custFattODS{
		
		public Z_FatturaODS__c 			fattOds	{get; set;}
		public Z_RigaOrdineServizio__c	rigaODS	{get; set;}
		
		public custFattODS(Z_RigaOrdineServizio__c rigaODS){
			
			this.rigaODS = rigaODS;
			fattOds = new Z_FatturaODS__c(Z_RigaOrdineServizio__c	= rigaODS.Id,
										  Z_OrdineServizio__c		= rigaODS.Z_Ordine_di_servizio__c,
										  Z_ImportoFattura__c		= (fattOds!=null && fattOds.Z_ImportoFattura__c!=null?
										  									fattOds.Z_ImportoFattura__c  : 
										  									rigaODS.Z_ImportoFatturabile__c));
			
		}
		
	}
}
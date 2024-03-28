/* Classe che mostra gli Impianti associati ad un Cliente nel caso in cui è l’installatore
 * dell'Impianto ma anche nel caso in cui è il cliente finale (solo se registrato a CRM)
 * oppure un Altro Cliente Coinvolto
 */
public class AssetOnAccount {

    public Boolean                error {get;set;}
    public List<CustomAsset>      listCustomIMP {get;set;}

    public AssetOnAccount (ApexPages.StandardController sc){

        try{
            error = true;
            // INIZIO - R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto
            //List<Asset> listAsset1 = [select Id, Name, Z_Formula_Status__c, InstallDate, Z_Cod_Impianto__c, Z_Codice_Impianto__c, 
            //									Z_Tipo_Impianto_Descr__c, Z_Localita_Impianto__c, AccountId, Z_Cliente_Finale__c 
            //							from Asset
            //							where AccountId = :sc.getId()];
            
            //List<Asset> listAsset2 = [select Id, Name, Z_Formula_Status__c, InstallDate, Z_Cod_Impianto__c, Z_Codice_Impianto__c, 
            //									Z_Tipo_Impianto_Descr__c, Z_Localita_Impianto__c, AccountId, Z_Cliente_Finale__c 
            //							from Asset
            //							where Z_Cliente_Finale__c = :sc.getId()]; 
            //
            
            //15/04/2016:ABorsani:aggiunto campo Description nelle query      
            List<Asset> listAsset1 = [select Id, Name, Z_Formula_Status__c, InstallDate, Z_Cod_Impianto__c, Z_Codice_Impianto__c, 
            								Z_Localita_Impianto__c, AccountId, Z_Cliente_Finale__c, Description
            							from Asset
            							where AccountId = :sc.getId()];
            	
            //15/04/2016:ABorsani:aggiunto campo Description nelle query 						
            List<Asset> listAsset2 = [select Id, Name, Z_Formula_Status__c, InstallDate, Z_Cod_Impianto__c, Z_Codice_Impianto__c, Z_Localita_Impianto__c, 
            								AccountId, Z_Cliente_Finale__c, Description
            							from Asset
            							where Z_Cliente_Finale__c = :sc.getId()];
            							          
            // FINE - R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto
            List<Asset> listAsset3 = new List<Asset>();
            
            // Ricavo gli Impianti nel caso in cui il cliente appartenga all'elenco correlato Altri Clienti Coinvolti
            String accOrig = [Select Name From Account Where Id = :sc.getId()].Name;
            List<Z_Altri_Clienti_Coinvolti_Impianto__c> lAccCoinv = [Select Z_Localita__c, Z_Impianto__c, Z_Funzione__c, Z_Cliente__c, Name, Id 
            															From Z_Altri_Clienti_Coinvolti_Impianto__c
            															Where Z_Cliente__c = :sc.getId()];
            if(!lAccCoinv.isEmpty()) {
            	
                List<String> lImpId = new List<String>();
                for(Z_Altri_Clienti_Coinvolti_Impianto__c cc: lAccCoinv) {  
                    lImpId.add(cc.Z_Impianto__c);   
                }
	            // INIZIO - R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto
                //listAsset3 = [select Id, Name, Z_Formula_Status__c, InstallDate, Z_Cod_Impianto__c, Z_Codice_Impianto__c, Z_Tipo_Impianto_Descr__c, 
                //						Z_Localita_Impianto__c, AccountId, Z_Cliente_Finale__c
                //				from Asset
                //				where Id IN :lImpId];
                //
                //15/04/2016:ABorsani:aggiunto campo Description nelle query          
                listAsset3 = [select Id, Name, Z_Formula_Status__c, InstallDate, Z_Cod_Impianto__c, Z_Codice_Impianto__c, Z_Localita_Impianto__c, 
                					AccountId, Z_Cliente_Finale__c, Description
                				from Asset
                				where Id IN :lImpId];             
            	// FINE - R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto
            }

            listCustomIMP = new List<CustomAsset>(); 
            
            //23/02/2016:ABorsani:gestione duplicati dalle singole query
            Set<Id> setIdImp = new Set<Id>();

            if(!listAsset1.isEmpty()) {
            	
            	//23/02/2016:ABorsani:sostituzione logica per duplicati
                //for(Asset a: listAsset1) {
                //    listCustomIMP.add(new CustomAsset(a,null));
                //}
                addAsset(listAsset1, null, setIdImp);
                //
                error = false;
            }
            
            if(!listAsset2.isEmpty()) {
            	
            	//23/02/2016:ABorsani:sostituzione logica per duplicati
                //for(Asset a: listAsset2) {
                //    listCustomIMP.add(new CustomAsset(a,null));
                //}
                addAsset(listAsset2, null, setIdImp);
                //
                error = false;           
            }
            
            if(!listAsset3.isEmpty()) {
            	
            	//23/02/2016:ABorsani:sostituzione logica per duplicati
                //for(Asset a: listAsset3) {                
                //    listCustomIMP.add(new CustomAsset(a,accOrig));
                //}
                addAsset(listAsset3, accOrig, setIdImp);
                //
                error = false;           
            }
            
        }catch(Exception e){
            SystemMessage.messageError(e);
        }        
    }
    
    //23/02/2016:ABorsani:gestione logica per duplicati
    void addAsset(List<Asset> listAsset, String accOrig, Set<Id> setIdImp){
    	
    	for(Asset a: listAsset)
    		if(!setIdImp.contains(a.Id)){
            	listCustomIMP.add(new CustomAsset(a,accOrig));
            	setIdImp.add(a.Id);
    		}
    }

    public PageReference nuovo() {
        PageReference page = new PageReference('');
        page.setRedirect(true);
        return page; 
    }

    public class CustomAsset {
    
        public Asset             imp{get; set;}
        public String            altroAcc{get; set;}

        public CustomAsset (Asset a, String aAcc) {
        
            imp = a;
            altroAcc = aAcc;
        
        }
    }

}
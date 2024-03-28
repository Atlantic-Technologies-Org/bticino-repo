/**
*
* Autore:       Carmine Barbuto
* Data:         22/06/2011
* Descrizione:  Classe per gestire la clonazione delle Tariffe con relativa
*             	associazione Tariffa-CAT.
*       
**/
public class TariffaClonaController {
        
    public List<CustomTariffa>  tariffe         {get; set;}
    public Z_Tariffa__c         dateTar         {get; set;}
	
	public Boolean				allCheck		{get; set;}
	public String				tariffaID		{get; set;}
	
    public TariffaClonaController(Apexpages.StandardController std)
    {
        Date oggi   = Date.today();
        tariffe    	= new List<CustomTariffa>();
        dateTar    	= new Z_Tariffa__c();
        allCheck	= true;
        tariffaID	= std.getId();
        
        // SCARICO TARIFFE VALIDE
        //27/01/2015:ABorsani:aggiunto campo Z_Modello__c
        List<Z_Tariffa__c> tList = [SELECT Id, Name, Z_ValidaAl__c, Z_ValidaDal__c, Z_CostoKm__c, Z_Manodopera__c, 
        									Z_CostoViaggio__c, Z_Fisso__c, Z_ParametroCAT__c, Z_SF_RecordTypeName__c, 
        									Z_Stato__c, Z_TipologiaIntervento__c, Z_TipoTariffa__c, Z_ForfaitMinuti__c,
        									Z_TipoServizio__c, Z_Modello__c, 
        									(SELECT Id, Name, Z_Tariffa__c, Z_CAT__c 
        									  FROM ClientiAssociati__r 
        									 WHERE Z_CAT__r.Z_Stato_Cliente__c =:Cost.cliAttivo) 
        							FROM Z_Tariffa__c 
        							WHERE Z_ValidaDal__c <=:oggi AND Z_ValidaAl__c >=:oggi];
            
        // AGGIUNGO TESTATA PER SETTAGGIO GLOBALE DATE
        CustomTariffa cmain = new CustomTariffa();
        cmain.selected 		= false;
        cmain.tariffa 		= dateTar;
        cmain.isHeader 		= true;
        tariffe.add(cmain); 
        
        // CREO LISTA TARIFFE
        for (Z_Tariffa__c curr :tList) {
            CustomTariffa ctemp = new CustomTariffa();
            Z_Tariffa__c ttemp = new Z_Tariffa__c();
            ttemp = curr.clone(false,true);
            ttemp.Z_ValidaDal__c = curr.Z_ValidaAl__c + 1;
            ttemp.Z_ValidaAl__c = null;
            ctemp.tariffa = ttemp;
            ctemp.relations = curr.ClientiAssociati__r.deepClone(false);
            ctemp.selected = true;
            ctemp.isHeader = false;
            //ctemp.catNum = curr.ClientiAssociati__r.size();
            tariffe.add(ctemp);
        }
    }
    
    // GESTIONE SELEZIONE-DESELEZIONE MASSIVA
    public void selectAll()
	{
		for (CustomTariffa curr :tariffe)
			curr.selected = true;
		
		allCheck = true;
	}
	
	public void deselectAll()
	{
		for (CustomTariffa curr :tariffe)
			curr.selected = false;
		
		allCheck = false;
	}
    
    // IMPOSTAZIONE MASSIVA DATE INIZIO E FINE
    public void fromAll()
    {
        for (CustomTariffa curr :tariffe)
            curr.tariffa.Z_ValidaDal__c = dateTar.Z_ValidaDal__c;
    }
    
    public void toAll()
    {
        for (CustomTariffa curr :tariffe)
            curr.tariffa.Z_ValidaAl__c = dateTar.Z_ValidaAl__c;
    }
    
    // CLONA TARIFFE
    public Pagereference cloneAll()
    {
    	Savepoint sp = Database.setSavepoint();
    	try{
    		
	        // Inserisco le tariffe
	        List<Z_Tariffa__c> tarInsert = new List<Z_Tariffa__c> ();
	        List<Z_TariffaCAT__c> catInsert = new List<Z_TariffaCAT__c>();
	        for (CustomTariffa curr :tariffe)
	            if (curr.selected)
	                tarInsert.add(curr.tariffa);
	            
	        
	        insert tarInsert;
	        // Ora ho gli id e posso inserire le associazioni con gli Account
	        for (CustomTariffa curr :tariffe)
	            if (curr.selected) 
	                for (Z_TariffaCAT__c tc :curr.relations) {
	                    Z_TariffaCAT__c temp = new Z_TariffaCAT__c();
	                    temp.Z_Tariffa__c = curr.tariffa.Id;
	                    temp.Name = curr.tariffa.Name;
	                    temp.Z_CAT__c = tc.Z_CAT__c;
	                    catInsert.add(temp);
	                }
	        
	        insert catInsert;
        	
    	}catch(Exception e){
    		SystemMessage.controllerError('TariffaClonaController', e);
    		Database.rollback(sp);
    		return null;
    	}
    	
        return  new Pagereference('/' + tariffaID);
    }
    
    public Pagereference closePage()
    {
    	return new Pagereference('/' + tariffaID);
    }
    
    public class CustomTariffa
    {
        public Z_Tariffa__c        		tariffa         {get; set;}
        public List<Z_TariffaCAT__c>  	relations       {get; set;}
        public Boolean                	selected        {get; set;}
        public Boolean                	isHeader        {get; set;}
        //public Integer             	catNum          {get; set;}
        
        public CustomTariffa(){
        }
    }
}
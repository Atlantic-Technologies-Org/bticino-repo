/**
*	Autore: 			Andrea Borsani
*	Data creazione:		14/09/2011
*	Modifica:			-
*	Descrizione:		Gestisce la creazione dei blocchi delle modalità di recupero
**/
public class BloccoModalitaRecupero {
	
	public List<CustBlocMDN>  	listBloccoMDN     	{get; set;}
	List<Z_BloccoMDN__c>		listBlocMDNToSave;
    public Z_BloccoMDN__c		dateBloccoMDN		{get; set;}
	
	public Boolean				allCheck			{get; set;}
	
	public BloccoModalitaRecupero(){
		
		Date oggi   		= Date.today();
        listBloccoMDN   	= new List<CustBlocMDN>();
        listBlocMDNToSave 	= new List<Z_BloccoMDN__c>();
        dateBloccoMDN  		= new Z_BloccoMDN__c();
        allCheck			= true;
        
        // Scarico elenco blocchi MDN
        List<Z_BloccoMDN__c> tList = [SELECT Id, Z_Cod_MDN__c, Z_Mod_Rec__c, Z_Valido_Dal__c, Z_Valido_Al__c, Z_AllowNextYear__c 
        							  FROM Z_BloccoMDN__c order by Z_Cod_MDN__c];
            
        // AGGIUNGO TESTATA PER SETTAGGIO GLOBALE DATE
        CustBlocMDN cmain = new CustBlocMDN();
        cmain.selected 		= false;
        cmain.bloccoMDN		= dateBloccoMDN;
        dateBloccoMDN.Z_Valido_Dal__c = oggi; //imposto la data di oggi
        dateBloccoMDN.Z_Valido_Al__c = Date.newInstance(oggi.year(),12,31); //imposto il 31-12 dell'anno attuale
        cmain.isHeader 		= true;
        listBloccoMDN.add(cmain); 
        
        // Creo elenco custom blocchi MDN
        for (Z_BloccoMDN__c curr :tList) {
            CustBlocMDN ctemp = new CustBlocMDN();
            ctemp.bloccoMDN = curr;
            ctemp.selected = true;
            ctemp.isHeader = false;
            listBloccoMDN.add(ctemp);
            listBlocMDNToSave.add(curr);
        }
	}
	
	// GESTIONE SELEZIONE-DESELEZIONE MASSIVA
    //public void selectAll()
	//{
		//for (CustomTariffa curr :tariffe) {
		//	curr.selected = true;
		//}
		//allCheck = true;
	//}
	
	//public void deselectAll()
	//{
		//for (CustomTariffa curr :tariffe) {
		//	curr.selected = false;
		//}
		//allCheck = false;
	//}
    
    // IMPOSTAZIONE MASSIVA DATE INIZIO E FINE
    public void fromAll()
    {
        for(CustBlocMDN curr :listBloccoMDN)
            curr.BloccoMDN.Z_Valido_Dal__c = dateBloccoMDN.Z_Valido_Dal__c;
            
        SystemMessage.clearMessages();
    }
    
    public void toAll()
    {
        for(CustBlocMDN curr :listBloccoMDN)
            curr.BloccoMDN.Z_Valido_Al__c = dateBloccoMDN.Z_Valido_Al__c;
            
        SystemMessage.clearMessages();
    }
    
    public void NextYearAll()
    {
        for(CustBlocMDN curr :listBloccoMDN)
            curr.BloccoMDN.Z_AllowNextYear__c = dateBloccoMDN.Z_AllowNextYear__c;
            
        SystemMessage.clearMessages();
    }
    
    // Salvataggio impostazioni
    public Pagereference saveAll()
    {
    	try{
	        update listBlocMDNToSave;
	        SystemMessage.messageConfirm('Salvataggio avvenuto correttamente');
    	}catch(Exception e){
    		SystemMessage.controllerError('BloccoModalitaRecupero', e);
    	}
        //Pagereference pageT = new Pagereference('/' + tariffaID);
    	//return pageT;
    	return null;
    }
    
    public Pagereference closePage()
    {
    	return new Pagereference('/apex/adminTabs');
    }
    
    public class CustBlocMDN
    {
        public Z_BloccoMDN__c        	bloccoMDN       {get; set;}
        public Boolean                	selected        {get; set;}
        public Boolean                	isHeader        {get; set;}
        
        public CustBlocMDN(){
        }
    }
/*
	List<SelectOption> listMR;
	public List<custModRec> listCustModRec	{get; set;}
	
	public BloccoModalitaRecupero(){
		
		//Estraggo l'elenco delle modalità di recupero attive dalla picklist
		Schema.DescribeFieldResult field = Opportunity.Z_Modalita_di_recupero__c.GetDescribe();
		
		listMR = new List<SelectOption>{new SelectOption('-1','Nessuno')};
		
        for(Schema.PickListEntry entry : field.GetPickListValues()){
        	system.debug('$$$ entry '+entry);
        	if(entry.isActive())
        		listMR.add(new SelectOption(entry.getValue(),entry.getValue()));
        }
        
        //Estaggo l'elenco dei blocchi sulle modalità di recupero
        for(Z_Modalita_Recupero__c mr: [select id,Z_Valido_Dal__c,Z_Valido_Al__c,Z_Mod_Rec__c,Z_AllowNextYear__c
        								from Z_Modalita_Recupero__c]){
        	listCustModRec.add(new custModRec(mr,listMR.clone()));								
        }
        									
	}
	
	public class custModRec{
		
		public boolean selected 				{get; set;}
		public Z_Modalita_Recupero__c mr		{get; set;}
		public List<SelectOption> listMR		{get; set;}
		public String selectedMR				{get; set;}
		
		public custModRec(Z_Modalita_Recupero__c mr, List<SelectOption> listMR){
			selected = false;
			this.mr = mr;
			this.listMR = listMR;
			selectedMR = mr.Z_Mod_Rec__c;
		}
	}
	
	public PageReference addMR(){
	
		return null;	
	}
	
	*/
}
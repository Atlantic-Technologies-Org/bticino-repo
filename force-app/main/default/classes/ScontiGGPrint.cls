// Roberto 23.09.2015
// Stampa Richieste Sconto
// Classe di test: Test_Print.cls
//
public class ScontiGGPrint {
	
	public Account acc 			{get;set;}
	public User uPrint 			{get;set;}
	public String dateNow 		{get;set;}
	public List<RiSc> lRs 		{get;set;}
    public List<FamSco> lFamSco {get;set;}
    public String logoBTPath 	{get;set;}
    
    List<Z_Richiesta_Sconti_GG__c> lRscList = new List<Z_Richiesta_Sconti_GG__c>();
    List<Z_Scontistica_GG__c> lFamScoList = new List<Z_Scontistica_GG__c>();
            
    public ScontiGGPrint(ApexPages.StandardController ctrl)
    {
        // Ricavo i Dettagli del cliente
        acc=[Select Id, Name, Z_IDCliente__c, Z_Partita_IVA__c, Z_Codice_Fiscale__c
               from Account 
              where id=:ctrl.getId()];
                   
        // Ricavo Le Richieste Sconto 
        lRs = new List<RiSc>();
        lRscList = [Select id, Name, Z_CodCli_Esic__c, Z_EsicEreditaSc__c,
        				   Z_Canale_Vendita__c, Z_Cliente_Esic_Eredita_da__c, 
        			  	   CreatedDate, LastModifiedDate 
                      From Z_Richiesta_Sconti_GG__c 
                     Where Z_AccountId__c = :acc.Id
                       and Z_Processata__c = false
                       limit 1];
                     
        system.debug('BOBH2O - AcCount ID: ' + acc.Id);
        system.debug('BOBH2O - Lista Richiesta Sconti: ' + lRscList);
                             
        if(!lRscList.isEmpty()) {
        	system.debug('BOBH2O - Lista Richiesta Sconti: ' + lRscList);
            for(Z_Richiesta_Sconti_GG__c rs: lRscList)
            {
                String dataCreaz;
                Date dtCreaz = rs.CreatedDate.date();  
                if(dtCreaz != null) dataCreaz = rs.CreatedDate.date().format(); 
                String dataUltimaMod;
                Date dtUM = rs.LastModifiedDate.date();  
                if(dtUM != null) dataUltimaMod = rs.LastModifiedDate.date().format(); 
                lRs.add(new RiSc (rs.Name, rs.Z_CodCli_Esic__c, rs.Z_EsicEreditaSc__c, rs.Z_Cliente_Esic_Eredita_da__c,
                                    rs.Z_Canale_Vendita__c, dataCreaz, dataUltimaMod )); 
            }
                                
	        // Recupero la famiglie di sconto
	        lFamSco = new List<FamSco>();
	        lFamScoList = [Select Id, Z_RichSco__c, Z_Prodotto__r.Name, Z_FSconto__c,
	        					  Z_Sconto__c,  Z_Sconto_2__c,  Z_Sconto_3__c, 
	                              Z_Sconto_4__c, Z_Sconto_AM25__c,   
	                              Z_Canale_Vendita__c
	                         from Z_Scontistica_GG__c
	                        where Z_RichSco__c = :lRscList[0].id ];
	                                        
	        if(!lFamScoList.isEmpty()) {       
	        	for(Z_Scontistica_GG__c sc: lFamScoList)
	            {
	            	
	                lFamSco.add(new FamSco (sc.Z_Prodotto__r.Name, sc.Z_FSconto__c, 
	                				sc.Z_Sconto__c, sc.Z_Sconto_2__c, sc.Z_Sconto_3__c,
	                                sc.Z_Sconto_4__c, sc.Z_Sconto_AM25__c, 
	                                sc.Z_Canale_Vendita__c )); 
	            }
        	}         
                             
	        // Inserisco data di stampa e utente
	        dateNow=datetime.now().format('dd/MM/yyyy');
	        uPrint = [select Id, Name from User where Id = :UserInfo.getUserId()];
	
	        // AFranzini: 08.03.2012 - Inserisco il LOGO BT   
	        PDFImages__c imgCustSett = PDFImages__c.getInstance();
	        logoBTPath=imgCustSett.logoBT__c;    
    	}      
    	
    }
    
    
    public class RiSc{
    
        public String Rs 		{get;set;}
        public String CodEsic 	{get;set;}
        public String ErDaCEsic	{get;set;}
        public string ErDaDEsic {get;set;}
        public String CanVen	{get;set;}
        public String DtCrea	{get;set;}
        public String dtUmod	{get;set;}
        
        public RiSc( String Rs,String CodEsic,String ErDaCEsic, Decimal ErDaDEsic, String CanVen,String DtCrea, String DtUmod ) {
        
            this.Rs 		= Rs;
            this.CodEsic	= CodEsic;
            this.ErDaCEsic 	= ErDaCEsic;
            this.ErDaDEsic	= ( ErDaDEsic == null ? '' : ErDaDEsic.format());
            this.CanVen 	= CanVen;
            this.DtCrea 	= DtCrea;
            this.DtUmod		= DtUmod;
        
        }
        
    }
    
    public class FamSco{
    	
        public String MacroFam	{get;set;}
        public String FamSco 	{get;set;}
        public String Sc1		{get;set;}
        public String Sc2		{get;set;}
        public String Sc3		{get;set;}
        public String Sc4		{get;set;}
        public String ScAm25	{get;set;}
        public String CanVen	{get;set;}
        
        public FamSco( String MacroFam,String FamSco, Decimal Sc1, Decimal Sc2,
        			   Decimal Sc3, Decimal Sc4, Decimal ScAm25, String CanVen ) {
        
            this.MacroFam 	= MacroFam;
            this.FamSco	  	= FamSco;
            this.Sc1 		= String.valueOf(Sc1);
            this.Sc2 		= String.valueOf(Sc2);
            this.Sc3 		= String.valueOf(Sc3);
            this.Sc4 		= String.valueOf(Sc4);
            this.ScAm25		= String.valueOf(ScAm25);
            this.CanVen		= CanVen;
        
        }
        
    }

}
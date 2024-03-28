@isTest
public class Test_CreazioneIntervento {

    public static Z_Intervento__c creaIntervento() {    
    	
    	Date dtToday = date.today(); 
    	
        return	new	Z_Intervento__c(RecordTypeId			=	getRecType_Amministratore().Id,
									Z_DataIntervento__c		=	dtToday-2,
									Z_DataRiferimento__c	=	dtToday,
									Z_DataGaranzia__c  		=	dtToday-10,
									Z_DataRichiesta__c 		=	dtToday-5,
									Z_Stato__c 				=	Cost.ModInt_STAGE_APERTO,
									Z_CliCAP__c				=	'20136',
									Z_CliCognome__c			=	'Cognome',
									Z_CliStreet__c 			=	'Via Pavia',
									Z_CliLocalita__c 		=	'Milano',
									Z_CliNome__c			=	'Nome',
									Z_CliProvincia__c 		=	'MI',
									Z_TipoAssistenza__c		=	'Intervento Standard',
									Z_Garanzia__c			=	'Garanzia',
									Z_GuastiCavi__c			=	'Cavo non idoneo',
									Z_CompComandi__c		=	'PBX',
									Z_CompSCS__c			=	'SCS Luci',
									Z_TipoImpianto__c 		=	'Radio',
									Z_Tipo_Impianto_Multi__c=	'Videoregistratore',
									Z_InstallatoreAnonimo__c=	true,
									Z_Durata__c 			=	'08:00', 
									Z_Tipo_Intervento__c	=	Cost.ModInt_RtName_Amm,
									Z_Num_Intervento_Man__c =	'0001',
									Z_StatoImpianto__c		=	'Funzionante');
    }
    
    public static Profile catRespProf{
    	
    	get{	
    			if(catRespProf==null)
    				catRespProf = [select id
					        		from profile
					        		where name='Z_CAT_RESPONSABILE'];
    			return catRespProf;
    	}
    	
    	set;
    }
    
	public static Profile getProfileResponsabile_CAT(){
		
        return catRespProf;
    }
    
    public static RecordType getRecType_Amministratore(){
    	
        return [select id
        		from RecordType
        		where developername='Amministrativo' AND 
        				SobjectType='Z_Intervento__c'];
    }
    
    public static Z_Tariffa__c creaTariffa(String tipoInterv, String tipoAssist){
    	
    	return new Z_Tariffa__c(Z_TipoServizio__c		=	tipoAssist,
								Z_ValidaDal__c			=	date.today(),
								Z_ValidaAl__c			=	date.today()+1,
								Z_TipologiaIntervento__c=	tipoInterv);
    	
    }
    
    public static Z_TariffaCAT__c creaTariffaCat(Account acc, Z_Tariffa__c tariffa){
    	
    	return new Z_TariffaCAT__c(Z_CAT__c		=	acc.Id,
									Z_Tariffa__c=	tariffa.Id);
    	
    }
    
    public static Z_AggregatoFattureMensili__c creaFatturaMensileCAT(){
    	
    	Z_AggregatoFattureMensili__c fatt=new Z_AggregatoFattureMensili__c();
    	fatt.Z_Stato__c='Aperto';
        return fatt;
    }
    
    public static Z_FatturaMensileCAT__c creaFatturaCAT(){
    	
    	Z_FatturaMensileCAT__c fatt=new Z_FatturaMensileCAT__c();
    	fatt.Z_Stato__c='In attesa documentazione';
        return fatt;
    }
    
    public static Z_RigheFatturaCAT__c getRigheFatturaCAT(Z_FatturaMensileCAT__c fmCAT, Z_Intervento__c interv){
    	
        return new Z_RigheFatturaCAT__c(Z_FatturaMensileCAT__c	= fmCAT.Id,
        								Z_ModuloIntervento__c 	= interv.Id);
    }
    
	public static Z_BuonoPrepagato__c creaBuonoPrepagato(){
		
        Z_BuonoPrepagato__c buono=new Z_BuonoPrepagato__c();
        buono.Z_Sequenza__c=1.0;
        return buono;
    }
    
    public static Z_DDT__c creaDDT(){
    	
        Z_DDT__c ddt=new Z_DDT__c();
        ddt.Z_Data__c=date.today();
        return ddt;
    }
    
    public static Z_RigaDDT__c creaRigaDDT(){
    	
        Z_RigaDDT__c rigaddt=new Z_RigaDDT__c();
  
        return rigaddt;
    }
    
	public static Z_Ordine__c creaOrdine(){
		
        Z_Ordine__c ordine=new Z_Ordine__c();
  		ordine.Z_Data__c=date.today();
  		ordine.Z_Stato__c=Cost.ORD_STAGE_APERTO;
        return ordine;
    }
    
	public static Z_RigaOrdine__c creaRigaOrdine(){
     	Z_RigaOrdine__c ro=new Z_RigaOrdine__c();
     	ro.Z_Quantita__c=1;
     	return ro;
	}
	
	public static Z_ContoDeposito__c creaContoDep(){
		
        return new Z_ContoDeposito__c();
    }
    
    public static Z_ContoDeposito__c creaContoDepNew(Product2 prod, Account acc){
    	
    	return	new Z_ContoDeposito__c(	Z_Prodotto__c	=	prod.Id,
										Z_CAT__c		=	acc.Id,
										Z_Quantita__c	=	5,
										Z_Impegnato__c	=	0);
    }
    
    public static Z_ContoAmministrativo__c creaContoAmm(String name){
    	
    	return new Z_ContoAmministrativo__c(name= name);
    }
    
    public static Z_ArticoloSostituito__c createArticoloSost(Z_Intervento__c modInt, Product2 prodInst, Product2 prodSost){
    	
    	return new Z_ArticoloSostituito__c (Z_Installato__c			=	prodInst.id,
											Z_Smontato__c			=	prodSost.id,
											Z_Stato__c				=	Cost.ArtSost_Stato_DaTenere,
											Z_Difettosita__c		=	'test',
											Z_Quantita__c			=	1,
											Z_ModuloIntervento__c	=	modInt.id);
    }
    
    public static Z_ContoDeposito__c createContDeposito(Account cat, Product2 prod){
    	
    	return new Z_ContoDeposito__c(
    					Z_Prodotto__c	= prod.Id,
    					Z_CAT__c		= cat.Id
				);
    }
    
    public static DefaultCat__c createDefaultCatCS(){
    	
    	return new DefaultCat__c(WS_URL__c='my url');
    }
}
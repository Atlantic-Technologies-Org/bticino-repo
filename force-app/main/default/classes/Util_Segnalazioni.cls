/**
*	Autore:			Ramona Tocchella
*	Data creazione: 24/05/2016
*	Descrizione:	Contiene costanti e metdo di utilità delle segnalazioni	 
*	Modifica:						
**/
public with sharing class Util_Segnalazioni {

	public static String VIS_UteCrea 	= '1';
	public static String VIS_RegCond 	= '2';

	public static String RECORD_TYPE_SP = 'SP_Segn_Preventivi'; 
 	public static String RECORD_TYPE_SP_ASS_STC = 'SP_Assegna_STC';
 	
	public static String RECORD_TYPE_MM = 'Microsegnalazione';
  	public static String RECORD_TYPE_MM_STC = 'MM_BO'; 
  	public static String RECORD_TYPE_MM_ASS_STC = 'Microsegnalazione_Assegna_STC';			

	//19/07/2016:ABorsani:aggiunta per metodi di test
	public static String RECORD_TYPE_SM = 'Segnalazione_di_Mercato';
	
	public static String objName = sObjectType.Z_Segnalazioni_Mercato__c.getSobjectType().getDescribe().getName();
	
	public static RecordType recTypeMM{
		
		get{ if(recTypeMM==null)
				recTypeMM = Util.retrieveRecordType(Util_Segnalazioni.RECORD_TYPE_MM,objName);
			return recTypeMM;
		}
		
		set;
	}
	
	public static RecordType recTypeMM_STC{
		
		get{ if(recTypeMM_STC==null)
				recTypeMM_STC= Util.retrieveRecordType(Util_Segnalazioni.RECORD_TYPE_MM_STC,objName);
			return recTypeMM_STC;
		}
		
		set;
	}

	public static RecordType recTypeMM_ASS_STC{
		
		get{ if(recTypeMM_ASS_STC==null)
				recTypeMM_ASS_STC= Util.retrieveRecordType(Util_Segnalazioni.RECORD_TYPE_MM_ASS_STC,objName);
			return recTypeMM_ASS_STC;
		}
		
		set;
	}
	
	public static RecordType recTypeSP{
		
		get{ if(recTypeSP==null)
				recTypeSP= Util.retrieveRecordType(Util_Segnalazioni.RECORD_TYPE_SP,objName);
			return recTypeSP;
		}
		
		set;
	}
	
	public static RecordType recTypeSP_ASS_STC{
		
		get{ if(recTypeSP_ASS_STC==null)
				recTypeSP_ASS_STC= Util.retrieveRecordType(Util_Segnalazioni.RECORD_TYPE_SP_ASS_STC,objName);
			return recTypeSP_ASS_STC;
		}
		
		set;
	}
	
}
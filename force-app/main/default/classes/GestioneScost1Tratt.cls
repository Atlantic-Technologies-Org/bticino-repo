/**
*	Autore: 		Andrea Borsani
*	Data creazione: 06/10/2010
*	Descrizione: 	contiene la logica per consentire la riapprovazione della trattativa
*					qualora superasse solo scostamento 1
*
*	Modifica:		24/04/2014:ABorsani: commentata buona parte del codice in quanto in caso
*					di superamento dello scostamento 1, gli approvatori rimangono gli stessi
*
*/
public class GestioneScost1Tratt
{
	//	29/04/2014:ABorsani: commenatato per utilizzare il metodo massivo
	//
	//public static String Soglia1Superata(Opportunity trat)
	//{
	//	//Recupera i dati necessari a riportare la trattativa in negoziazione
	//	// La trattativa deve ritornare nella fase di negoziazione
    //    //trat.Z_Stato_Approvazione__c = Cost.IN_APPROVAZIONE;
    //    trat.StageName = Cost.STAGE_NAME_NEGOZIAZIONE;
    //    String msg=null;
    //    trat.Z_scostamento1_sup__c = true;

        //24/04/2014:ABorsani: commentata in quanto la riapprovazione farà riferimento agli utenti
        //						presenti sulla trattativa
        /*
        //Recupero il coordinatore e la region dell'utente proprietario della trattativa
        User userTrat = [select id,Z_Coordinatore__c,Z_Region_Utente__c from User
        				 where id=:trat.OwnerId];

       	system.debug('$$$ userTrat '+userTrat);
        boolean missingApprover = false;


        if(userTrat.Z_Coordinatore__c==null)
        {  	//Nessun coordinatore specificato: verifico che esista il RM

        	//Recupero il RM della region dell'utente titolare della trattativa
        	List<User> userRM=[select id from User
        				where UserRole.Name like :(Cost.RUOLO_RM+'-'+userTrat.Z_Region_Utente__c)
        				and isActive=true];

        	if(userRm.isEmpty())
        	{
        		// 11/01/2011:ABorsani: commentata affinché gli utenti che creano le trattative "fuori"
        		//						dalla gerarchia, possano superare la soglia 1
        		//
        		////Generare eccezione perchè NON esiste l'approvatore
        		//missingApprover = true;
        		//msg = 'NON esiste o risulta disattivato il RM a cui richiedere l\'approvazione della trattativa.'+
        		//      +'Contattare l\'amministratore del sistema.';
        		//
        		//11/01/2011:ABorsani: ripristino i campi della trattativa
        		trat.StageName = Cost.STAGE_NAME_VINTA;
  				trat.Z_scostamento1_sup__c = false;

        		system.debug('$$$ nessun approvatore trovato');
        	} //if(userRm.isEmpty())
        	else
        	{
        		trat.Z_Approvatore1__c = userRM.get(0).id;
        		trat.Z_Ruolo_Appr1__c= Cost.RUOLO_RM;
        	}
        } //if(userTrat.Z_Coordinatore__c==null)
        else
        {
        	//Recupero il coordinatore della region dell'utente titolare della trattativa
        	List<User> coordList=[select id,UserRole.Name from User
        				where id=:userTrat.Z_Coordinatore__c and isActive=true];

        	if(coordList.isEmpty())
        	{
        		//Generare eccezione perchè NON esiste l'approvatore
        		missingApprover = true;
        		msg = 'NON esiste o risulta disattivato il coordinatore a cui richiedere l\'approvazione della trattativa.'
        			+'Contattare l\'amministratore del sistema.';
        		system.debug('$$$ nessun approvatore trovato');
        	} //if(coordList.isEmpty())
        	else
        	{
        		User u = coordList.get(0);
        		trat.Z_Approvatore1__c = u.id;
        		//Se il ruolo inzia con COO allora il campo varrà COO;
        		//se il ruolo inizia con RM allora il campo varrà RM altrimenti ci sarà il nome completo del ruolo
        		trat.Z_Ruolo_Appr1__c= u.UserRole.Name.startsWith(Cost.RUOLO_COO)?Cost.RUOLO_COO:(u.UserRole.Name.startsWith(Cost.RUOLO_RM)?Cost.RUOLO_RM:u.UserRole.Name);
        	}
        } // else di if(userTrat.Z_Coordinatore__c==null)

		if(!missingApprover)
		{
			 //Cancellazione eventuali vecchi approvatori sulla trattativa
			 system.debug('$$$ cancellazione vecchi approvatori');
    		 trat.Z_Approvatore2__c = null;
        	 trat.Z_Ruolo_Appr2__c= null;
        	 trat.Z_Approvatore3__c = null;
        	 trat.Z_Ruolo_Appr3__c= null;
        	 trat.Z_Approvatore4__c = null;
        	 trat.Z_Ruolo_Appr4__c= null;
        	 trat.Z_Approvatore5__c = null;
        	 trat.Z_Ruolo_Appr5__c= null;
		}
		*/
	//	return msg;
	//}

	//SZOCCHI: da rimuovere. Sostituito da metodo con Trattativa__c
	/*public static void Soglia1Superata(Map<Id,Opportunity> mapTrat,Map<Id,String> mapOptyError)
	{
		//24/04/2014:ABorsani: commentata in quanto la riapprovazione farà riferimento agli utenti
        //					presenti sulla trattativa
		Map<Id,Id> mapTratOwner = new Map<Id,Id>();
		Set<Id> setOwnerId = new Set<Id>();

		for(Opportunity trat: mapTrat.values()){

			//Recupera i dati necessari a riportare la trattativa in negoziazione
			// La trattativa deve ritornare nella fase di negoziazione
	        //trat.Z_Stato_Approvazione__c = Cost.IN_APPROVAZIONE;
	        trat.StageName = Cost.STAGE_NAME_NEGOZIAZIONE;
	        trat.Z_scostamento1_sup__c = true;

	        //29/04/2014:ABorsani: il passaggio su COO/RM rimane solo dove le trattative
	        //						sono state autoapprovate, cioè non hanno approvatori
	      	if(trat.Z_Approvatore1__c==null && trat.Z_MKO__c!=null){
      			mapTratOwner.put(trat.Id,trat.OwnerId);
      			if(!setOwnerId.contains(trat.OwnerId))
      				setOwnerId.add(trat.OwnerId);
	      	}
		} //for(Opportunity trat: mapTrat.values())

		if(!mapTratOwner.isEmpty()){

			//24/04/2014:ABorsani: commentata in quanto la riapprovazione farà riferimento agli utenti
	        //					presenti sulla trattativa
	        //Recupero il coordinatore e la region dell'utente proprietario della trattativa
	        //26/06/2018:ABorsani:sostituzione campo Z_Region_Utente__c con Z_Area__c CRM-1073: nuova org vendita
	        Map<Id,User> listOwnerTrat = new Map<Id,User>([select id,Z_Coordinatore__c, Z_Area__c //Z_Region_Utente__c
							        						from User
							        				 		where id in :setOwnerId]);

	        boolean missingApprover = false;
	        String msg;

	        Map<Id,Id> mapUserCoord = new Map<Id,Id>();
	        Set<Id> setUserCoord = new Set<Id>();

	        Map<Id,String> mapUserRegion = new Map<Id,String>();
	        Set<String> setUserReg = new Set<String>();

	        for(User userTrat: listOwnerTrat.values())
	        {
	        	system.debug('$$$ userTrat '+userTrat);
	        	if(userTrat.Z_Coordinatore__c==null)
	        	{
	        		//es id, R01; id,R14
	        		//26/06/2018:ABorsani:sostituzione campo Z_Region_Utente__c con Z_Area__c CRM-1073: nuova org vendita
	        		//String reg = userTrat.Z_Region_Utente__c;
	        		String reg = userTrat.Z_Area__c;

	        		mapUserRegion.put(userTrat.Id,reg);
	        		if(!setUserReg.contains(Cost.RUOLO_RM+'-'+reg))
	        			setUserReg.add(Cost.RUOLO_RM+'-'+reg);
	        	}
	        	else
	        	{
	        		mapUserCoord.put(userTrat.Id,userTrat.Z_Coordinatore__c);
	        		if(!setUserCoord.contains(userTrat.Z_Coordinatore__c))
	        			setUserCoord.add(userTrat.Z_Coordinatore__c);
	        	}
	        } //for(User u: listOwnerTrat)


	      	Map<Id,User> mapUserRM=new Map<Id,User>([select id,UserRole.Name from User
	        				where UserRole.Name in :setUserReg
	        				and isActive=true]);

	        Map<String,Id> mapRegRM = new Map<String,Id>();
	        for(Id rmId: mapUserRM.keySet())
	        	mapRegRM.put(mapUserRM.get(rmId).UserRole.Name, rmId);

	       	Map<Id,User> mapCoordList=new Map<Id,User>([select id,UserRole.Name from User
	        				where id in :setUserCoord and isActive=true]);

	       	User userTrat= null;
	       	User rm = null;
	       	User coord = null;
	       	String roleName = null;

	       	//11/01/2011:ABorsani: questo set conterrà l'elenco delle trattative che
	       	//NON devono andare in approvazione
	       	Set<Id> setTratNoRM = new Set<Id>();

	        for(Opportunity trat: mapTrat.values())
			{
				userTrat=listOwnerTrat.get(trat.OwnerId);
				if(userTrat.Z_Coordinatore__c==null)
				{	//Nessun coordinatore specificato: verifico che esista il RM

					//RM
					roleName= Cost.RUOLO_RM+'-'+mapUserRegion.get(userTrat.Id);
					rm= mapUserRM.get(mapRegRM.get(roleName));

					if(rm==null)
		        	{
		        		//11/01/2011:ABorsani: commentata perché gli utenti che creano le trattative "fuori"
	        			//					  dalla gerarchia possano superare la soglia 1
	        			//
		        		////Generare eccezione perchè NON esiste l'approvatore
		        		//missingApprover = true;
		        		//msg = 'NON esiste o risulta disattivato il RM a cui richiedere l\'approvazione della trattativa.'+
		        		//      +'Contattare l\'amministratore del sistema.';
		        		//mapOptyError.put(trat.id,msg);
		        		//

		        		//11/01/2011:ABorsani: aggiungo la trattativa nell'elenco di quelle da rimuovere
		        		//dal processo di approvazione
		        		setTratNoRM.add(trat.Id);

		        	} //if(userRm.isEmpty())
		        	else
		        	{
		        		trat.Z_Approvatore1__c = rm.id;
		        		trat.Z_Ruolo_Appr1__c= roleName;
		        		system.debug('$$$ trat.Z_App1 '+rm.id+' - ruolo '+roleName);
		        	}
				} //if(userTrat.Z_Coordinatore__c==null)
				else
				{
					//COORD
					coord= mapCoordList.get(userTrat.Z_Coordinatore__c);

					if(coord==null)
		        	{
		        		//Generare eccezione perchè NON esiste l'approvatore
		        		missingApprover = true;
		        		msg = 'NON esiste o risulta disattivato il coordinatore a cui richiedere l\'approvazione della trattativa.'
		        			+'Contattare l\'amministratore del sistema.';
		        		mapOptyError.put(trat.id,msg);
		        	} //if(coordList.isEmpty())
		        	else
		        	{

		        		trat.Z_Approvatore1__c = coord.id;
		        		//Se il ruolo inzia con COO allora il campo varrà COO;
		        		//se il ruolo inizia con RM allora il campo varrà RM altrimenti ci sarà il nome completo del ruolo
		        		trat.Z_Ruolo_Appr1__c= coord.UserRole.Name.startsWith(Cost.RUOLO_COO)?Cost.RUOLO_COO:(coord.UserRole.Name.startsWith(Cost.RUOLO_RM)?Cost.RUOLO_RM:coord.UserRole.Name);
		        	}
				} //else di if(userTrat.Z_Coordinatore__c==null)

				if(!missingApprover)
				{
					 //Cancellazione eventuali vecchi approvatori sulla trattativa
					 system.debug('$$$ cancellazione vecchi approvatori');
		    		 trat.Z_Approvatore2__c = null;
		        	 trat.Z_Ruolo_Appr2__c= null;
		        	 trat.Z_Approvatore3__c = null;
		        	 trat.Z_Ruolo_Appr3__c= null;
		        	 trat.Z_Approvatore4__c = null;
		        	 trat.Z_Ruolo_Appr4__c= null;
		        	 trat.Z_Approvatore5__c = null;
		        	 trat.Z_Ruolo_Appr5__c= null;
				} //if(!missingApprover)

			} //for(Opportunity trat: mapTrat.values())

			if(!mapOptyError.isEmpty())
				//Rimuovo le trattative andate in errore;
				for(Id id: mapOptyError.keySet())
					mapTrat.remove(id);

			//11/01/2011:ABorsani: le trattative nel set non possiedono né coordinatore né il RM
			if(!setTratNoRM.isEmpty())
				//Rimuovo le trattative che NON devono essere riapprovate
				for(Id id: setTratNoRM)
					mapTrat.remove(id);

		} //if(!mapTratOwner.isEmpty())
	}*/

	//SZOCCHI: Nuovo metodo su Trattativa__c
	public static void Soglia1Superata(Map<Id,Trattativa__c> mapTrat,Map<Id,String> mapOptyError)
	{
		//24/04/2014:ABorsani: commentata in quanto la riapprovazione farà riferimento agli utenti
        //					presenti sulla trattativa
		Map<Id,Id> mapTratOwner = new Map<Id,Id>();
		Set<Id> setOwnerId = new Set<Id>();

		for(Trattativa__c trat: mapTrat.values()){

			//Recupera i dati necessari a riportare la trattativa in negoziazione
			// La trattativa deve ritornare nella fase di negoziazione
	        //trat.Z_Stato_Approvazione__c = Cost.IN_APPROVAZIONE;
	        trat.Fase__c = '03';
	        trat.Soglia_Scost1_Superata__c = true;

	        //29/04/2014:ABorsani: il passaggio su COO/RM rimane solo dove le trattative
	        //						sono state autoapprovate, cioè non hanno approvatori
			system.debug('Soglia1Superata::trat: '+trat);
	      	if(trat.Approvatore_1__c==null && trat.Approvatore_MKO1__c!=null){
      			mapTratOwner.put(trat.Id,trat.OwnerId);
      			if(!setOwnerId.contains(trat.OwnerId))
      				setOwnerId.add(trat.OwnerId);
	      	}
		} //for(Trattativa__c trat: mapTrat.values())

		if(!mapTratOwner.isEmpty()){

			//24/04/2014:ABorsani: commentata in quanto la riapprovazione farà riferimento agli utenti
	        //					presenti sulla trattativa
	        //Recupero il coordinatore e la region dell'utente proprietario della trattativa
	        //26/06/2018:ABorsani:sostituzione campo Z_Region_Utente__c con Z_Area__c CRM-1073: nuova org vendita
	        Map<Id,User> listOwnerTrat = new Map<Id,User>([select id,Z_Coordinatore__c, Z_Area__c //Z_Region_Utente__c
							        						from User
							        				 		where id in :setOwnerId]);

	        boolean missingApprover = false;
	        String msg;

	        Map<Id,Id> mapUserCoord = new Map<Id,Id>();
	        Set<Id> setUserCoord = new Set<Id>();

	        Map<Id,String> mapUserRegion = new Map<Id,String>();
	        Set<String> setUserReg = new Set<String>();

	        for(User userTrat: listOwnerTrat.values())
	        {
	        	system.debug('$$$ userTrat '+userTrat);
	        	if(userTrat.Z_Coordinatore__c==null)
	        	{
	        		//es id, R01; id,R14
	        		//26/06/2018:ABorsani:sostituzione campo Z_Region_Utente__c con Z_Area__c CRM-1073: nuova org vendita
	        		//String reg = userTrat.Z_Region_Utente__c;
	        		String reg = userTrat.Z_Area__c;

	        		mapUserRegion.put(userTrat.Id,reg);
	        		if(!setUserReg.contains(Cost.RUOLO_RM+'-'+reg))
	        			setUserReg.add(Cost.RUOLO_RM+'-'+reg);
	        	}
	        	else
	        	{
	        		mapUserCoord.put(userTrat.Id,userTrat.Z_Coordinatore__c);
	        		if(!setUserCoord.contains(userTrat.Z_Coordinatore__c))
	        			setUserCoord.add(userTrat.Z_Coordinatore__c);
	        	}
	        } //for(User u: listOwnerTrat)


	      	Map<Id,User> mapUserRM=new Map<Id,User>([select id,UserRole.Name from User
	        				where UserRole.Name in :setUserReg
	        				and isActive=true]);

	        Map<String,Id> mapRegRM = new Map<String,Id>();
	        for(Id rmId: mapUserRM.keySet())
	        	mapRegRM.put(mapUserRM.get(rmId).UserRole.Name, rmId);

	       	Map<Id,User> mapCoordList=new Map<Id,User>([select id,UserRole.Name from User
	        				where id in :setUserCoord and isActive=true]);

	       	User userTrat= null;
	       	User rm = null;
	       	User coord = null;
	       	String roleName = null;

	       	//11/01/2011:ABorsani: questo set conterrà l'elenco delle trattative che
	       	//NON devono andare in approvazione
	       	Set<Id> setTratNoRM = new Set<Id>();

	        for(Trattativa__c trat: mapTrat.values())
			{
				userTrat=listOwnerTrat.get(trat.OwnerId);
				if(userTrat.Z_Coordinatore__c==null)
				{	//Nessun coordinatore specificato: verifico che esista il RM

					//RM
					roleName= Cost.RUOLO_RM+'-'+mapUserRegion.get(userTrat.Id);
					rm= mapUserRM.get(mapRegRM.get(roleName));

					if(rm==null)
		        	{
		        		//11/01/2011:ABorsani: commentata perché gli utenti che creano le trattative "fuori"
	        			//					  dalla gerarchia possano superare la soglia 1
	        			//
		        		////Generare eccezione perchè NON esiste l'approvatore
		        		//missingApprover = true;
		        		//msg = 'NON esiste o risulta disattivato il RM a cui richiedere l\'approvazione della trattativa.'+
		        		//      +'Contattare l\'amministratore del sistema.';
		        		//mapOptyError.put(trat.id,msg);
		        		//

		        		//11/01/2011:ABorsani: aggiungo la trattativa nell'elenco di quelle da rimuovere
		        		//dal processo di approvazione
		        		setTratNoRM.add(trat.Id);

		        	} //if(userRm.isEmpty())
		        	else
		        	{
		        		trat.Approvatore_1__c = rm.id;
		        		trat.Ruolo_Approv1__c= roleName;
		        		system.debug('$$$ trat.Z_App1 '+rm.id+' - ruolo '+roleName);
		        	}
				} //if(userTrat.Z_Coordinatore__c==null)
				else
				{
					//COORD
					coord= mapCoordList.get(userTrat.Z_Coordinatore__c);

					if(coord==null)
		        	{
		        		//Generare eccezione perchè NON esiste l'approvatore
		        		missingApprover = true;
		        		msg = 'NON esiste o risulta disattivato il coordinatore a cui richiedere l\'approvazione della trattativa.'
		        			+'Contattare l\'amministratore del sistema.';
		        		mapOptyError.put(trat.id,msg);
		        	} //if(coordList.isEmpty())
		        	else
		        	{

		        		trat.Approvatore_1__c = coord.id;
		        		//Se il ruolo inzia con COO allora il campo varrà COO;
		        		//se il ruolo inizia con RM allora il campo varrà RM altrimenti ci sarà il nome completo del ruolo
		        		trat.Ruolo_Approv1__c= coord.UserRole.Name.startsWith(Cost.RUOLO_COO)?Cost.RUOLO_COO:(coord.UserRole.Name.startsWith(Cost.RUOLO_RM)?Cost.RUOLO_RM:coord.UserRole.Name);
		        	}
				} //else di if(userTrat.Z_Coordinatore__c==null)

				if(!missingApprover)
				{
					 //Cancellazione eventuali vecchi approvatori sulla trattativa
					 system.debug('$$$ cancellazione vecchi approvatori');
		    		 trat.Approvatore_2__c = null;
		        	 trat.Ruolo_Approv2__c= null;
		        	 trat.Approvatore_3__c = null;
		        	 trat.Ruolo_Approv3__c= null;
		        	 trat.Approvatore_4__c = null;
		        	 trat.Ruolo_Approv4__c= null;
		        	 trat.Approvatore_5__c = null;
		        	 trat.Ruolo_Approv5__c= null;
				} //if(!missingApprover)

			} //for(Trattativa__c trat: mapTrat.values())

			if(!mapOptyError.isEmpty())
				//Rimuovo le trattative andate in errore;
				for(Id id: mapOptyError.keySet())
					mapTrat.remove(id);

			//11/01/2011:ABorsani: le trattative nel set non possiedono né coordinatore né il RM
			if(!setTratNoRM.isEmpty())
				//Rimuovo le trattative che NON devono essere riapprovate
				for(Id id: setTratNoRM)
					mapTrat.remove(id);

		} //if(!mapTratOwner.isEmpty())
	}
}
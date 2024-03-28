/**
* 	Autore: Andrea Borsani
* 	Data creazione: 10/06/2010
*	NOTA: questa classe è la copia di Fatturato Manager, sviluppata da Emanuele Martini,
*         prima che quest'ultima fosse modificata il 10/06/2010
**/

public class FatturatoManagerView 
{
    public Opportunity						trat {get; set;}
    public List<Z_Righe_MDN__c>				righe {get; set;}
    public List<RigheFatturato>				rf {get; set;}
    
    public String							periodo1 {get; set;}
    public String							periodo2 {get; set;}
    public String							periodo3 {get; set;}
    public String							periodo4 {get; set;}
    public String							periodo5 {get; set;}
    public String							periodo6 {get; set;}
    public String							periodo7 {get; set;}
    public String							periodo8 {get; set;}
    public String							periodo9 {get; set;}
    public String							periodo10 {get; set;}
    public String							periodo11 {get; set;}
    public String							periodo12 {get; set;}
    
    public Decimal							tot1 {get; set;}
    public Decimal							tot2 {get; set;}
    public Decimal							tot3 {get; set;}
    public Decimal							tot4 {get; set;}
    public Decimal							tot5 {get; set;}
    public Decimal							tot6 {get; set;}
    public Decimal							tot7 {get; set;}
    public Decimal							tot8 {get; set;}
    public Decimal							tot9 {get; set;}
    public Decimal							tot10 {get; set;}
    public Decimal							tot11 {get; set;}
    public Decimal							tot12 {get; set;}
    
	public Double							fatturatoTotale {get; set;}
    
    public Boolean							conf1 {get; set;}
    public Boolean							conf2 {get; set;}
    public Boolean							conf3 {get; set;}
    public Boolean							conf4 {get; set;}
    public Boolean							conf5 {get; set;}
    public Boolean							conf6 {get; set;}
    public Boolean							conf7 {get; set;}
    public Boolean							conf8 {get; set;}
    public Boolean							conf9 {get; set;}
    public Boolean							conf10 {get; set;}
    public Boolean							conf11 {get; set;}
    public Boolean							conf12 {get; set;}
    
    public FatturatoManagerView(ApexPages.StandardController controller)
    {
        if(ApexPages.currentPage().getParameters().get('idTrattativa')!=null)
        {
        	trat = [Select Id, Name, N_mesi__c,StageName,Z_Tipo_Negoziazione__c,Z_scostamento1_sup__c, Z_Fatturato_Target__c, Z_Flag_OneShot__c, Z_InsFattCompl__c,Z_Valido_dal__c 
        	        From Opportunity 
        	        Where id=:ApexPages.currentPage().getParameters().get('idTrattativa')];
        
	        if(!trat.Z_Flag_OneShot__c)
	        {
				this.loadRighe();
				rf = new List<RigheFatturato>();
	            if(righe.size()>0)
				{
					for(Z_Righe_MDN__c riga: righe)
						if(riga.Righe_fatturato__r.size()>0)
							rf.add(new RigheFatturato(riga));
						/*
						
						  //31/05/2010:ABorsani aggiunto caso mancanza righe fatturato
						else
							if(trat.StageName==Cost.STAGE_NAME_VINTA && trat.Z_Flag_OneShot__c==false && (trat.Z_Tipo_Negoziazione__c==Cost.NEGOZIAZIONE_01 || trat.Z_Tipo_Negoziazione__c==Cost.NEGOZIAZIONE_02 || trat.Z_Tipo_Negoziazione__c==Cost.NEGOZIAZIONE_05))
							{
								if(CreaFatturatiNulli(trat,riga))
									rf.add(new RigheFatturato(riga));
							} //if(trat.StageName==Cost.STAGE_NAME_VINTA && trat.Z_Flag_OneShot__c==false && (trat.Z_Tipo_Negoziazione__c==Cost.NEGOZIAZIONE_01 || trat.Z_Tipo_Negoziazione__c==Cost.NEGOZIAZIONE_02 || trat.Z_Tipo_Negoziazione__c==Cost.NEGOZIAZIONE_05))
							
						*/
					/*this.calcoloTotMese();
					this.caricaPeriodi(false);
					this.caricaConf();
	                  */      
					if(trat.Z_InsFattCompl__c)
						ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.INFO, 'Inserimento del fatturato per questa trattativa completato.'));
				}else
				{
					ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.ERROR, 'Nessuna riga trattativa inserita.');
					ApexPages.addMessage(m);
				}
	        }else
	        {
				ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.ERROR, 'Non è possibile gestire il fatturato di trattative One-Shot.');
				ApexPages.addMessage(m);
	        }
        }else
        {
        	trat = [Select Id, Name, Z_scostamento1_sup__c, Z_Fatturato_Target__c, Z_Flag_OneShot__c, Z_InsFattCompl__c From Opportunity Where id=:controller.getId()];
			if(!trat.Z_Flag_OneShot__c)
	        {
				//righe = [Select id, Name, Z_Codice_prodotto__c, (Select id, Name, Z_Fatturato_Effettivo__c, Z_Dal__c, Z_Al__c, Z_Confermato__c From Righe_fatturato__r order by Z_Dal__c) From Z_Righe_MDN__c Where Z_Trattativa__c=:trat.Id];
				loadRighe();
				rf = new List<RigheFatturato>();
	            if(righe.size()>0)
				{
					for(Z_Righe_MDN__c riga: righe)
						if(riga.Righe_fatturato__r.size()>0)
							rf.add(new RigheFatturato(riga));
					this.caricaPeriodi(true);
					this.caricaConf();    
				}
	        }
        }
    }
    
    private void loadRighe()
    {
        //righe = [Select id, Name, Z_Codice_prodotto__c, Z_Fatt_Target_Famiglia__c, Z_Fatt_Sconto_Finale__c, (Select id, Name, Z_Fatturato_Effettivo__c, Z_Dal__c, Z_Al__c, Z_Confermato__c From Righe_fatturato__r order by Z_Dal__c) From Z_Righe_MDN__c Where Z_Trattativa__c=:trat.Id];
        
        //12/10/2010:ABorsani:aggiunto campi per fatturato potenziale e (Righe MDN) 	Z_Recupero_Effettivo__c
        righe = [Select id, Name, Z_Codice_prodotto__c, Z_Fatt_Target_Famiglia__c, Z_Fatt_Sconto_Finale__c,
        					Z_Recupero_Effettivo__c,Z_Rec_Pot__c,Z_Fatt_Pot__c,
        				(Select id, Name, Z_Fatturato_Effettivo__c, Z_Dal__c, Z_Al__c, Z_Confermato__c,
        				  Z_Fatt_Pot__c,Z_Rec_Pot__c,Z_Recupero_Effettivo__c 
        				 From Righe_fatturato__r order by Z_Dal__c) 
        		 From Z_Righe_MDN__c 
        		 Where Z_Trattativa__c=:trat.Id];
    }
    
    /*
    * Richiama il calcolo dei fatturati totali per periodo aggiornando la pagina VF
    */
    //27/10/2010:ABorsani: commentato perché la classe viene usata per una pagina che mostra
    // i fatturati senza dare la possibilità di modificare gli importi
    /*public PageReference quickSave()
    {
        this.calcoloTotMese();
        this.checkChiusuraFatturati(false);
        if(trat.Z_InsFattCompl__c)
			ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.INFO, 'Inserimento del fatturato per questa trattativa completato.'));
        return null;
    }
    */
    /*
    * - Richiama il calcolo dei fatturati totali per periodo, verificando che non venga superata l'ultima soglia di scostamento.
    * - Se non viene superata la soglia di scostamento, viene generata una lista contenente i soli record di fatturato da aggiornare.
    * - Aggiorna i record di fatturato.
    * - Se l'update non va a buon fine viene segnalato e vengono ricaricate le informazioni delle righe MDN per recuperare i periodi
    * effettivamente confermati.
    */
    //27/10/2010:ABorsani: commentato perché la classe viene usata per una pagina che mostra
    // i fatturati senza dare la possibilità di modificare gli importi
    /*public PageReference save()
    {
        PageReference page = null;
        
        List<Z_Fatturato_Periodo__c> fattToUpdate = new List<Z_Fatturato_Periodo__c>();
        
        if(this.calcoloTotMese())
        {
			for(Integer i=0; i<rf.get(0).periodi; i++)
			{
				for(RigheFatturato curr: rf)
				{
					Boolean up = false;
					if(curr.righeFattPer.get(i).Z_Fatturato_Effettivo__c!=curr.getFattPeriodo(i))
					{
						curr.righeFattPer.get(i).Z_Fatturato_Effettivo__c = curr.getFattPeriodo(i);
						up = true;
                    }
					if(this.getConf(i) && !curr.righeFattPer.get(i).Z_Confermato__c)
                    {
						curr.righeFattPer.get(i).Z_Confermato__c = true;
						up = true;
                    }
                    
                    if(up)
						fattToUpdate.add(curr.righeFattPer.get(i));
            	}
       		}
        
        	try{
                update fattToUpdate;
                this.checkChiusuraFatturati(true);
                page = new PageReference('/'+trat.Id);
        	}catch(DMLException e)
        	{
            	ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, SystemMessage.getWellFormedMessage(e)));
				this.loadRighe();
				this.caricaConf();
        	}catch(Exception e)
        	{
            	SystemMessage.controllerError('RigheMDN_Manager', e);
        	}
		}
           
		return page;
	}
    
    public PageReference cancel()
    {
        PageReference page = new PageReference('/'+trat.Id);
        page.setRedirect(true);
        return page;
    }
    */
    /*
    * Calcola il valore del fatturato totale per ogni periodo. Inoltre verifica se il fatturato effettivo totale
    * non superi la soglia di scostamento. 
    */
    //27/10/2010:ABorsani: commentato perché la classe viene usata per una pagina che mostra
    // i fatturati senza dare la possibilità di modificare gli importi
   /* public Boolean calcoloTotMese()
    {
        for(Integer i=0; i<12; i++)
                this.setTot(i,0);
        
        for(Integer i=0; i<12; i++)
                for(RigheFatturato curr: rf)
                        this.setTot(i,this.getTot(i)+curr.getFattPeriodo(i));
        
        fatturatoTotale = tot1+tot2+tot3+tot4+tot5+tot6+tot7+tot8+tot9+tot10+tot11+tot12;
        
        //FattEffettivo:2FattTarget=X:100
        Double fattEffPerc = (fatturatoTotale*100)/(trat.Z_Fatturato_Target__c);
        MDN__c mdnCost = MDN__c.getInstance();
        if(fattEffPerc>(mdnCost.SogliaScostamento2__c+100))
        {
                ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.ERROR, 'Il fatturato inserito genera un recupero effettivo troppo elevato.');
            ApexPages.addMessage(m);
                        this.loadRighe();
                this.caricaConf();
            return false;
        }else if(fattEffPerc>(mdnCost.SogliaScostamento1__c+100))
        {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.WARNING, 'Il fatturato effettivo ha superato del '+mdnCost.SogliaScostamento1__c+'% il fatturato target.'));
                return true;
        }else
        {
                return true;
        }
    }
    
    private void checkChiusuraFatturati(Boolean up)
    {
        Integer ultimoPeriodo = righe.get(0).Righe_fatturato__r.size()-1;
        if(this.getConf(ultimoPeriodo))
        {
			trat.Z_InsFattCompl__c = true;
			if(up)
				update trat;
        }
    }
    */
    /*
    * A seconda del numero di periodi di validità della trattativa e del mese corrente,
    * vengono popolate le variabili contenenti un Stringa che mostri mese-anno del periodo.
    */
    public void caricaPeriodi(Boolean all)
    {
        List<Z_Fatturato_Periodo__c> fatt =  righe.get(0).Righe_fatturato__r;
        if(fatt.size()>0 && ((Date.today().month()-1)>=fatt[0].Z_Dal__c.month() || all))
                periodo1 = fatt[0].Z_Dal__c.month() + '-' + fatt[0].Z_Dal__c.year();
        if(fatt.size()>1 && ((Date.today().month()-1)>=fatt[1].Z_Dal__c.month() || all))
                periodo2 = fatt[1].Z_Dal__c.month() + '-' + fatt[1].Z_Dal__c.year();
        if(fatt.size()>2 && ((Date.today().month()-1)>=fatt[2].Z_Dal__c.month() || all))
                periodo3 = fatt[2].Z_Dal__c.month() + '-' + fatt[2].Z_Dal__c.year();
        if(fatt.size()>3 && ((Date.today().month()-1)>=fatt[3].Z_Dal__c.month() || all))
                periodo4 = fatt[3].Z_Dal__c.month() + '-' + fatt[3].Z_Dal__c.year();
        if(fatt.size()>4 && ((Date.today().month()-1)>=fatt[4].Z_Dal__c.month() || all))
                periodo5 = fatt[4].Z_Dal__c.month() + '-' + fatt[4].Z_Dal__c.year();
        if(fatt.size()>5 && ((Date.today().month()-1)>=fatt[5].Z_Dal__c.month() || all))
                periodo6 = fatt[5].Z_Dal__c.month() + '-' + fatt[5].Z_Dal__c.year();
        if(fatt.size()>6 && ((Date.today().month()-1)>=fatt[6].Z_Dal__c.month() || all))
                periodo7 = fatt[6].Z_Dal__c.month() + '-' + fatt[6].Z_Dal__c.year();
        if(fatt.size()>7 && ((Date.today().month()-1)>=fatt[7].Z_Dal__c.month() || all))
                periodo8 = fatt[7].Z_Dal__c.month() + '-' + fatt[7].Z_Dal__c.year();
        if(fatt.size()>8 && ((Date.today().month()-1)>=fatt[8].Z_Dal__c.month() || all))
                periodo9 = fatt[8].Z_Dal__c.month() + '-' + fatt[8].Z_Dal__c.year();
        if(fatt.size()>9 && ((Date.today().month()-1)>=fatt[9].Z_Dal__c.month() || all))
                periodo10 = fatt[9].Z_Dal__c.month() + '-' + fatt[9].Z_Dal__c.year();
        if(fatt.size()>10 && ((Date.today().month()-1)>=fatt[10].Z_Dal__c.month() || all))
                periodo11 = fatt[10].Z_Dal__c.month() + '-' + fatt[10].Z_Dal__c.year();
        if(fatt.size()>11 && ((Date.today().month()-1)>=fatt[11].Z_Dal__c.month() || all))
                periodo12 = fatt[11].Z_Dal__c.month() + '-' + fatt[11].Z_Dal__c.year();
    }
    
    public void caricaConf()
    {
        List<Z_Fatturato_Periodo__c> fatt =  righe.get(0).Righe_fatturato__r;
        if(fatt.size()>0)
                conf1= fatt[0].Z_Confermato__c;
        if(fatt.size()>1)
                conf2= fatt[1].Z_Confermato__c;
        if(fatt.size()>2)
                conf3= fatt[2].Z_Confermato__c;
        if(fatt.size()>3)
                conf4= fatt[3].Z_Confermato__c;
        if(fatt.size()>4)
                conf5= fatt[4].Z_Confermato__c;
        if(fatt.size()>5)
                conf6= fatt[5].Z_Confermato__c;
        if(fatt.size()>6)
                conf7= fatt[6].Z_Confermato__c;
        if(fatt.size()>7)
                conf8= fatt[7].Z_Confermato__c;
        if(fatt.size()>8)
                conf9= fatt[8].Z_Confermato__c;
        if(fatt.size()>9)
                conf10= fatt[9].Z_Confermato__c;
        if(fatt.size()>10)
                conf11= fatt[10].Z_Confermato__c;
        if(fatt.size()>11)
                conf12= fatt[11].Z_Confermato__c;
    }
    
    public Boolean getConf(Integer periodo)
    {
        if(periodo==0)
                return conf1;
        else if(periodo==1)
                return conf2;
        else if(periodo==2)
                return conf3;
        else if(periodo==3)
                return conf4;
        else if(periodo==4)
                return conf5;
        else if(periodo==5)
                return conf6;
        else if(periodo==6)
                return conf7;
        else if(periodo==7)
                return conf8;
        else if(periodo==8)
                return conf9;
        else if(periodo==9)
                return conf10;
        else if(periodo==10)
                return conf11;
        else if(periodo==11)
                return conf12;
        else
                return null;
    }
    
    public Decimal getTot(Integer periodo)
    {
        if(periodo==0)
                return tot1;
        else if(periodo==1)
                return tot2;
        else if(periodo==2)
                return tot3;
        else if(periodo==3)
                return tot4;
        else if(periodo==4)
                return tot5;
        else if(periodo==5)
                return tot6;
        else if(periodo==6)
                return tot7;
        else if(periodo==7)
                return tot8;
        else if(periodo==8)
                return tot9;
        else if(periodo==9)
                return tot10;
        else if(periodo==10)
                return tot11;
        else if(periodo==11)
                return tot12;
        else
                return null;
    }
    
    public void setTot(Integer periodo, Decimal valore)
    {
        if(periodo==0)
                tot1 = valore;
        else if(periodo==1)
                tot2 = valore;
        else if(periodo==2)
                tot3 = valore;
        else if(periodo==3)
                tot4 = valore;
        else if(periodo==4)
                tot5 = valore;
        else if(periodo==5)
                tot6 = valore;
        else if(periodo==6)
                tot7 = valore;
        else if(periodo==7)
                tot8 = valore;
        else if(periodo==8)
                tot9 = valore;
        else if(periodo==9)
                tot10 = valore;
        else if(periodo==10)
                tot11 = valore;
        else if(periodo==11)
                tot12 = valore;
    }
    
   /* private boolean CreaFatturatiNulli(Opportunity trat,Z_Righe_MDN__c riga)
	{
		List<Z_Fatturato_Periodo__c> listFatt=new List<Z_Fatturato_Periodo__c>();
		
		Date month= null;

		Integer mese = trat.Z_Valido_dal__c.month();
		for(Integer i=0; i<trat.N_mesi__c; i++)
		{
			Z_Fatturato_Periodo__c fat = new Z_Fatturato_Periodo__c();
			fat.Z_Righe_MDN__c = riga.Id;
			fat.Z_Fatturato_Effettivo__c = 0;
			fat.Z_Confermato__c = false;
			fat.Z_Dal__c = date.newInstance(trat.Z_Valido_dal__c.year(), mese, 1);
			fat.Z_Al__c = date.newInstance(trat.Z_Valido_dal__c.year(), mese, Date.daysInMonth(trat.Z_Valido_dal__c.year(), mese));
			listFatt.add(fat);
			mese++;
		}

		List<Database.SaveResult> srs=Database.insert(listFatt, true);
		
		boolean retVal=true;
		
		for(Database.SaveResult sr: srs )
			if(!sr.isSuccess())
			{
				retVal = false;
				break;
			}
	
		return retVal;
	}
    */
  
}
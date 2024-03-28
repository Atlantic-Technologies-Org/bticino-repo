/**
* Emanuele Martini
* Data: 31 Marzo 2010
**/

public class RigheFatturato 
{
	public Z_Righe_MDN__c					riga {get; set;}
	public List<Z_Fatturato_Periodo__c>		righeFattPer {get; set;}
	public Integer							periodi {get; set;}
	
	public Double                  		fatt1 {get; set;}
    public Double                  		fatt2 {get; set;}
    public Double                  		fatt3 {get; set;}
    public Double                  		fatt4 {get; set;}
    public Double                  		fatt5 {get; set;}
    public Double                  		fatt6 {get; set;}
    public Double                  		fatt7 {get; set;}
    public Double                  		fatt8 {get; set;}
    public Double                  		fatt9 {get; set;}
    public Double                  		fatt10 {get; set;}
    public Double                  		fatt11 {get; set;}
    public Double                  		fatt12 {get; set;}
    
    public Decimal						fatturatoTotale {get {return fatt1+fatt2+fatt3+fatt4+fatt5+fatt6+fatt7+fatt8+fatt9+fatt10+fatt11+fatt12;} set;}
	
	//12/10/2010:ABorsani: variabili per totale recupero
	public Double                  		rec1 {get; set;}
    public Double                  		rec2 {get; set;}
    public Double                  		rec3 {get; set;}
    public Double                  		rec4 {get; set;}
    public Double                  		rec5 {get; set;}
    public Double                  		rec6 {get; set;}
    public Double                  		rec7 {get; set;}
    public Double                  		rec8 {get; set;}
    public Double                  		rec9 {get; set;}
    public Double                  		rec10 {get; set;}
    public Double                  		rec11 {get; set;}
    public Double                  		rec12 {get; set;}
    
    public Decimal						recTot {get {return rec1+rec2+rec3+rec4+rec5+rec6+rec7+
    																rec8+rec9+rec10+rec11+rec12;} set;}
	
	
	//01/10/2010:ABorsani: aggiunta variabile per definire fino a quale periodo i fatturati
	// che hanno superato la soglia diventano definitivi
	public Integer 						periodoToBlocked {get;set;}  
	public boolean 						hasFattPot 		{get;set;}
	
	public RigheFatturato(Z_Righe_MDN__c riga)
	{
		this.riga = riga;
		this.righeFattPer = riga.Righe_fatturato__r;
		this.periodi = righeFattPer.size();
		periodoToBlocked = 0;
		hasFattPot = false;

		Z_Fatturato_Periodo__c fattTemp;
		
		if(this.periodi>0)
		{
			fattTemp = this.righeFattPer.get(0);
			
			if(fattTemp.Z_Confermato__c)
			{
				fatt1 = fattTemp.Z_Fatturato_Effettivo__c!=null? fattTemp.Z_Fatturato_Effettivo__c:0;
				rec1 = fattTemp.Z_Recupero_Effettivo__c!=null? fattTemp.Z_Recupero_Effettivo__c:0;
			}
			else
			{
				fatt1 = fattTemp.Z_Fatt_Pot__c!=null? fattTemp.Z_Fatt_Pot__c:0;
				rec1 = fattTemp.Z_Rec_Pot__c!=null? fattTemp.Z_Rec_Pot__c:0;
				
				if(!hasFattPot)
					hasFattPot = fatt1>0? true : false;	
			}

		}
		else
		{
			fatt1 = 0;
			rec1 = 0;
		}
		
		if(this.periodi>1)
		{
			fattTemp = this.righeFattPer.get(1);
			if(fattTemp.Z_Confermato__c)
			{
				fatt2 = fattTemp.Z_Fatturato_Effettivo__c!=null? fattTemp.Z_Fatturato_Effettivo__c:0;
				rec2 = fattTemp.Z_Recupero_Effettivo__c!=null? fattTemp.Z_Recupero_Effettivo__c:0;
			}
			else
			{
				fatt2 = fattTemp.Z_Fatt_Pot__c!=null? fattTemp.Z_Fatt_Pot__c:0;
				rec2 = fattTemp.Z_Rec_Pot__c!=null? fattTemp.Z_Rec_Pot__c:0;
				if(!hasFattPot)
					hasFattPot = fatt2>0? true : false;	
			}

		}
		else
		{
			fatt2 = 0;
			rec2 = 0;
		}
					
		if(this.periodi>2)
		{
			fattTemp = this.righeFattPer.get(2);
			if(fattTemp.Z_Confermato__c)
			{
				fatt3 = fattTemp.Z_Fatturato_Effettivo__c!=null? fattTemp.Z_Fatturato_Effettivo__c:0;
				rec3 = fattTemp.Z_Recupero_Effettivo__c!=null? fattTemp.Z_Recupero_Effettivo__c:0;
			}
			else
			{
				fatt3 = fattTemp.Z_Fatt_Pot__c!=null?fattTemp.Z_Fatt_Pot__c:0;
				rec3 = fattTemp.Z_Rec_Pot__c!=null?fattTemp.Z_Rec_Pot__c:0;
				if(!hasFattPot)
					hasFattPot = fatt3>0? true : false;
			}
	
		}
		else
		{
			fatt3 = 0;
			rec3 = 0;
		}
			
		if(this.periodi>3)
		{
			fattTemp = this.righeFattPer.get(3);
			if(fattTemp.Z_Confermato__c)
			{
				fatt4 = fattTemp.Z_Fatturato_Effettivo__c!=null? fattTemp.Z_Fatturato_Effettivo__c:0;
				rec4 = fattTemp.Z_Recupero_Effettivo__c!=null? fattTemp.Z_Recupero_Effettivo__c:0;
			}
			else
			{
				fatt4 = fattTemp.Z_Fatt_Pot__c!=null? fattTemp.Z_Fatt_Pot__c:0;
				rec4 = fattTemp.Z_Rec_Pot__c!=null? fattTemp.Z_Rec_Pot__c:0;
				if(!hasFattPot)
					hasFattPot = fatt4>0? true : false;
			}
	
		}
		else
		{
			fatt4 = 0;
			rec4 = 0;
		}
					
		if(this.periodi>4)
		{
			fattTemp = this.righeFattPer.get(4);
			if(fattTemp.Z_Confermato__c)
			{
				fatt5 = fattTemp.Z_Fatturato_Effettivo__c!=null? fattTemp.Z_Fatturato_Effettivo__c:0;
				rec5 = fattTemp.Z_Recupero_Effettivo__c!=null? fattTemp.Z_Recupero_Effettivo__c:0;
			}
			else
			{
				fatt5 = fattTemp.Z_Fatt_Pot__c!=null? fattTemp.Z_Fatt_Pot__c:0;
				rec5 = fattTemp.Z_Rec_Pot__c!=null? fattTemp.Z_Rec_Pot__c:0;
				if(!hasFattPot)
					hasFattPot = fatt5>0? true : false;
			}
	
		}
		else
		{
			fatt5 = 0;
			rec5 = 0;
		}
		
		if(this.periodi>5)
		{
			fattTemp = this.righeFattPer.get(5);
			if(fattTemp.Z_Confermato__c)
			{
				fatt6 = fattTemp.Z_Fatturato_Effettivo__c!=null? fattTemp.Z_Fatturato_Effettivo__c:0;
				rec6 = fattTemp.Z_Recupero_Effettivo__c!=null? fattTemp.Z_Recupero_Effettivo__c:0;
			}
			else
			{
				fatt6 = fattTemp.Z_Fatt_Pot__c!=null? fattTemp.Z_Fatt_Pot__c:0;
				rec6 = fattTemp.Z_Rec_Pot__c!=null? fattTemp.Z_Rec_Pot__c:0;
				if(!hasFattPot)
					hasFattPot = fatt6>0? true : false;
			}
	
		}
		else
		{
			fatt6 = 0;
			rec6 = 0;
		}
		
		if(this.periodi>6)
		{
			fattTemp = this.righeFattPer.get(6);
			if(fattTemp.Z_Confermato__c)
			{
				fatt7 = fattTemp.Z_Fatturato_Effettivo__c!=null? fattTemp.Z_Fatturato_Effettivo__c:0;
				rec7 = fattTemp.Z_Recupero_Effettivo__c!=null? fattTemp.Z_Recupero_Effettivo__c:0;
			}
			else
			{
				fatt7 = fattTemp.Z_Fatt_Pot__c!=null? fattTemp.Z_Fatt_Pot__c:0;
				rec7 = fattTemp.Z_Rec_Pot__c!=null? fattTemp.Z_Rec_Pot__c:0;
				if(!hasFattPot)
					hasFattPot = fatt7>0? true : false;
			}
	
		}
		else
		{
			fatt7 = 0;
			rec7 = 0;
		}
			
		if(this.periodi>7)
		{
			fattTemp = this.righeFattPer.get(7);
			if(fattTemp.Z_Confermato__c)
			{
				fatt8 = fattTemp.Z_Fatturato_Effettivo__c!=null? fattTemp.Z_Fatturato_Effettivo__c:0;
				rec8 = fattTemp.Z_Recupero_Effettivo__c!=null? fattTemp.Z_Recupero_Effettivo__c:0;
			}
			else
			{
				fatt8 = fattTemp.Z_Fatt_Pot__c!=null? fattTemp.Z_Fatt_Pot__c:0;
				rec8 = fattTemp.Z_Rec_Pot__c!=null? fattTemp.Z_Rec_Pot__c:0;
				if(!hasFattPot)
					hasFattPot = fatt8>0? true : false;
			}

		}
		else
		{
			fatt8 = 0;
			rec8 = 0;
		}
			
		if(this.periodi>8)
		{
			fattTemp = this.righeFattPer.get(8);
			if(fattTemp.Z_Confermato__c)
			{
				fatt9 = fattTemp.Z_Fatturato_Effettivo__c!=null? fattTemp.Z_Fatturato_Effettivo__c:0;
				rec9 = fattTemp.Z_Recupero_Effettivo__c!=null? fattTemp.Z_Recupero_Effettivo__c:0;
			}
			else
			{
				fatt9 = fattTemp.Z_Fatt_Pot__c!=null? fattTemp.Z_Fatt_Pot__c:0;
				rec9 = fattTemp.Z_Rec_Pot__c!=null? fattTemp.Z_Rec_Pot__c:0;
				if(!hasFattPot)
					hasFattPot = fatt9>0? true : false;
			}

		}
		else
		{
			fatt9 = 0;
			rec9 = 0;
		}
		
		if(this.periodi>9)
		{
			fattTemp = this.righeFattPer.get(9);
			if(fattTemp.Z_Confermato__c)
			{
				fatt10 = fattTemp.Z_Fatturato_Effettivo__c!=null? fattTemp.Z_Fatturato_Effettivo__c:0;
				rec10 = fattTemp.Z_Recupero_Effettivo__c!=null? fattTemp.Z_Recupero_Effettivo__c:0;
			}
			else
			{
				fatt10 = fattTemp.Z_Fatt_Pot__c!=null? fattTemp.Z_Fatt_Pot__c:0;
				rec10 = fattTemp.Z_Rec_Pot__c!=null? fattTemp.Z_Rec_Pot__c:0;
				if(!hasFattPot)
					hasFattPot = fatt10>0? true : false;
			}

		}
		else
		{
			fatt10 = 0;
			rec10 = 0;
		}
		
		if(this.periodi>10)
		{
			fattTemp = this.righeFattPer.get(10);
			if(fattTemp.Z_Confermato__c)
			{
				fatt11 = fattTemp.Z_Fatturato_Effettivo__c!=null? fattTemp.Z_Fatturato_Effettivo__c:0;
				rec11 = fattTemp.Z_Recupero_Effettivo__c!=null? fattTemp.Z_Recupero_Effettivo__c:0;
			}
			else
			{
				fatt11 = fattTemp.Z_Fatt_Pot__c!=null? fattTemp.Z_Fatt_Pot__c:0;
				rec11 = fattTemp.Z_Rec_Pot__c!=null? fattTemp.Z_Rec_Pot__c:0;
				if(!hasFattPot)
					hasFattPot = fatt11>0? true : false;
			}

		}
		else
		{
			fatt11 = 0;
			rec11 = 0;
		}
		
		if(this.periodi>11)
		{
			fattTemp = this.righeFattPer.get(11);
			if(fattTemp.Z_Confermato__c)
			{
				fatt12 = fattTemp.Z_Fatturato_Effettivo__c!=null? fattTemp.Z_Fatturato_Effettivo__c:0;
				rec12 = fattTemp.Z_Recupero_Effettivo__c!=null? fattTemp.Z_Recupero_Effettivo__c:0;
			}
			else
			{
				fatt12 = fattTemp.Z_Fatt_Pot__c!=null? fattTemp.Z_Fatt_Pot__c:0;
				rec12 = fattTemp.Z_Rec_Pot__c!=null? fattTemp.Z_Rec_Pot__c:0;
				if(!hasFattPot)
					hasFattPot = fatt12>0? true : false;
			}

		}
		else
		{
			fatt12 = 0;
			rec12 = 0;
		}
		
		fattTemp = null;
	}
	
	public Double getFattPeriodo(Integer periodo)
	{
		if(periodo==0)
			return fatt1;
		else if(periodo==1)
			return fatt2;
		else if(periodo==2)
			return fatt3;
		else if(periodo==3)
			return fatt4;
		else if(periodo==4)
			return fatt5;
		else if(periodo==5)
			return fatt6;
		else if(periodo==6)
			return fatt7;
		else if(periodo==7)
			return fatt8;
		else if(periodo==8)
			return fatt9;
		else if(periodo==9)
			return fatt10;
		else if(periodo==10)
			return fatt11;
		else if(periodo==11)
			return fatt12;
		else
			return null;
	}
	
	public Double getRecPeriodo(Integer periodo)
	{
		//system.debug('$$$ righeFATT periodo '+periodo);
		if(periodo==0)
			return rec1;
		else if(periodo==1)
			return rec2;
		else if(periodo==2)
			return rec3;
		else if(periodo==3)
			return rec4;
		else if(periodo==4)
			return rec5;
		else if(periodo==5)
			return rec6;
		else if(periodo==6)
			return rec7;
		else if(periodo==7)
			return rec8;
		else if(periodo==8)
			return rec9;
		else if(periodo==9)
			return rec10;
		else if(periodo==10)
			return rec11;
		else if(periodo==11)
			return rec12;
		else
			return null;
	}
}
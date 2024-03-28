/**
*	Autore:			Andrea Borsani
*	Data creazione: 07/07/2014
*	Descrizione:	Contiene metodi di utilità relativi alla gestione dei decimali
*
**/
public class Util_Decimal {

	public static decimal arrotondaValore(decimal disc, integer scaleValore, 
										boolean isMultipliedBy100){
		
		if(!isMultipliedBy100)
			disc *= 100;
                                    
        if(disc.scale()>scaleValore)
            disc = disc.setScale(scaleValore,RoundingMode.HALF_UP);
          
        if(!isMultipliedBy100)
        	disc /=100;
		
		return disc;
	}
	
	public static decimal getFieldValue(decimal value){
		
		return value!=null?value:0;
	}
	
	public static String formatLocalValue(Decimal dec, integer numDecPlaces, String decSeparator){
		
		String sDecFormat	= dec.format();
		integer decSepPos 	= sDecFormat.indexOf(decimalSep);
		
		decSeparator = (decSeparator==null? decimalSep: decSeparator);
		
		String decPlaces = '';
		
		if(decSepPos>-1){
			String sDec 		= String.valueOf(dec.stripTrailingZeros());
			//Extracting decimal places
			decPlaces 	= sDec.subString(sDec.indexOf('.')+1);
			
			boolean applyDecPlacesFormat = (numDecPlaces!=null);
			boolean showDecPlaces = (numDecPlaces!=null && numDecPlaces>0);
			if(showDecPlaces){
				
				integer len = numDecPlaces - decPlaces.length();
				if(len>0) //Adding zeros
					for(integer i=0;i<len;i++)
						decPlaces = decPlaces +'0';
				else
					if(len<0)	//Removing exceeding decimal places
							decPlaces = decPlaces.subString(0,decPlaces.length()-(-len));
								
			} //if(showDecPlaces)
			
			//Adding decimal places to integer part
			sDecFormat			= sDecFormat.subString(0,sDecFormat.indexOf(decimalSep))+decSeparator
											+((applyDecPlacesFormat || showDecPlaces)?decPlaces:'');
		}else{
			
			if(numDecPlaces!=null && numDecPlaces>0){
				
				integer len = numDecPlaces - decPlaces.length();
				if(len>0) //Adding zeros
					for(integer i=0;i<len;i++)
						decPlaces = decPlaces +'0';
					
				sDecFormat	= sDecFormat+ decSeparator +decPlaces;
			}	
		}
		
		return sDecFormat;
	}
	
	public static String decimalSep{
		get{
			if(decimalSep==null){
				Decimal dec= 0.1;
				decimalSep = dec.format().subString(1,2);
			}
			
			return decimalSep;
		}
		
		set;
	}	
}
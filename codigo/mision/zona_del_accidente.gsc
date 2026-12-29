// ---------------------------------------------------------------------------
// Modo historia: "Zona del accidente" (version 3).
// Corre sobre la partida de Supervivencia de Crash: las oleadas ponen los
// enemigos y este guion pone los objetivos. Los puntos son los de la mision
// original coop_defense_mp_crash_tropical, tomados del proyecto
// nucleur16/cod-offline-1.1.1.13. Los textos son propios.
// ---------------------------------------------------------------------------
historia_mision()
{
	level endon( "survival_over" );
	codolPrintLn( "HISTORIA_MISION: cargada" );
	while ( !isDefined( historia_cerca( ( 0, 0, 0 ), 0 ) ) )
		wait 0.5;
	wait 2;

	historia_cargar_mapa();
	level.historia_titulo = historia_texto( 70, 2.0, ( 1, 0.8, 0.2 ) );
	level.historia_objetivo = historia_texto( 100, 1.4, ( 1, 1, 1 ) );
	level.historia_ayuda = historia_texto( 122, 1.4, ( 0.6, 0.9, 1 ) );
	level.historia_numero = historia_texto( 142, 1.6, ( 0.4, 1, 0.5 ) );
	level.historia_numero.alpha = 0;

	level.historia_titulo setText( "ZONA DEL ACCIDENTE" );
	level.historia_objetivo setText( "Tu helicoptero cayo en territorio enemigo." );
	wait 6;
	level.historia_titulo.alpha = 0;

	pc = ( -550, 2152, 400 );
	heli = ( 480, 440, 148 );
	puerta = ( 1636, 411, 308 );
	historia_ir( "1 de 5: ve a la oficina (segundo piso)", pc, 130, 0, "oficina" );
	historia_usar( "2 de 5: conecta el equipo a la computadora", "Manten ^3[{+activate}]^7 para conectar", pc, 170, 1.5, 0, "computadora" );
	historia_descarga( pc, 450, 75 );
	historia_ir( "4 de 5: vuelve al helicoptero caido", heli, 200, 1, "helicoptero" );
	historia_usar( "4 de 5: pon los explosivos en el helicoptero", "Manten ^3[{+activate}]^7 para poner los explosivos", heli, 260, 3, 1, "explosivos" );
	level thread historia_explosion( ( 499, 427, 170 ) );
	historia_ir( "5 de 5: alejate y ve a la subida de la azotea", puerta, 150, 2, "puerta" );
	historia_usar( "5 de 5: sube a la azotea por esta puerta", "Manten ^3[{+activate}]^7 para subir", puerta, 200, 1, 2, "subida" );
	historia_subir( puerta );

	level.historia_objetivo setText( "Aguanta: el helicoptero de rescate esta llegando" );
	level.historia_numero.alpha = 1;
	for ( i = 20; i > 0; i-- )
	{
		level.historia_numero setValue( i );
		wait 1;
	}
	level.historia_numero.alpha = 0;
	level.historia_titulo setText( "MISION CUMPLIDA" );
	level.historia_titulo.alpha = 1;
	level.historia_objetivo setText( "Los datos de Vazquez estan a salvo." );
	codolPrintLn( "HISTORIA_MISION: cumplida" );
	wait 7;
	// Sale como partida abandonada: no registra oleadas que no se jugaron.
	level thread maps\mp\gametypes\_survival_match::finish( false, "leave" );
}

historia_texto( y, escala, color )
{
	t = newHudElem();
	t.horzAlign = "center";
	t.vertAlign = "top";
	t.alignX = "center";
	t.alignY = "top";
	t.x = 0;
	t.y = y;
	t.font = "default";
	t.fontScale = escala;
	t.color = color;
	t.alpha = 1;
	t.sort = 100;
	t.hideWhenInMenu = true;
	return t;
}

// Jugador en pie dentro del radio; con radio 0 vale cualquier distancia.
historia_cerca( punto, radio )
{
	if ( !isDefined( level.players ) )
		return undefined;
	foreach ( player in level.players )
	{
		if ( !isDefined( player ) || !isDefined( player.survival_cash ) )
			continue;
		if ( isDefined( player.isbot ) && player.isbot )
			continue;
		enpie = player maps\mp\gametypes\_survival_laststand::standing();
		if ( !enpie )
			continue;
		dz = player.origin[2] - punto[2];
		if ( radio == 0 || ( distance( player.origin, punto ) <= radio && dz < 90 && dz > -70 ) )
			return player;
	}
	return undefined;
}

historia_marca( punto )
{
	m = newHudElem();
	m.x = punto[0];
	m.y = punto[1];
	m.z = punto[2] + 40;
	m.archived = false;
	m.hideWhenInMenu = true;
	m.color = ( 1, 0.8, 0.2 );
	m setShader( "objpoint_default", 16, 16 );
	m setWaypoint( true, true, false );
	m.historia_brillo = spawnFx( level.survival_wallet_glow, punto + ( 0, 0, 24 ) );
	triggerFx( m.historia_brillo );
	return m;
}

historia_quitar_marca( m )
{
	if ( isDefined( m.historia_brillo ) )
		m.historia_brillo delete();
	m destroy();
}

// Red de caminos del mapa: posicion, siguiente nodo y metros para cada destino
// (0 oficina, 1 helicoptero, 2 azotea).
historia_cargar_mapa()
{
	d = historia_datos();
	level.historia_nodos = [];
	level.historia_puntos = [];
	for ( i = 0; i < d.size; i++ )
	{
		v = strTok( d[i], " " );
		level.historia_puntos[i] = ( int( v[0] ), int( v[1] ), int( v[2] ) );
		n = [];
		for ( k = 3; k < 9; k++ )
			n[k - 3] = int( v[k] );
		level.historia_nodos[i] = n;
		if ( i % 40 == 39 )
			wait 0.05;
	}
	codolPrintLn( "HISTORIA_MISION: mapa" );
}

// Nodo mas cercano; la altura pesa mas para no confundir los pisos.
historia_nodo( origen )
{
	mejor = 0;
	menor = 99999999;
	for ( i = 0; i < level.historia_puntos.size; i++ )
	{
		p = level.historia_puntos[i];
		dz = ( p[2] - origen[2] ) * 3;
		dx = p[0] - origen[0];
		dy = p[1] - origen[1];
		c = dx * dx + dy * dy + dz * dz;
		if ( c < menor )
		{
			menor = c;
			mejor = i;
		}
	}
	return mejor;
}

historia_ir( texto, punto, radio, destino, paso )
{
	level.historia_objetivo setText( texto );
	level.historia_ayuda setText( "Sigue la marca. Metros que faltan:" );
	level.historia_numero.alpha = 1;
	m = undefined;
	nodoMarca = -2;
	metrosAntes = -1;
	aviso = "camina";
	while ( !isDefined( historia_cerca( punto, radio ) ) )
	{
		player = historia_cerca( punto, 0 );
		if ( isDefined( player ) )
		{
			nodo = historia_nodo( player.origin );
			metros = level.historia_nodos[nodo][destino + 3];
			sigue = nodo;
			for ( i = 0; i < 6; i++ )
			{
				if ( distance( player.origin, level.historia_puntos[sigue] ) > 220 )
					break;
				sigue = level.historia_nodos[sigue][destino];
			}
			lugar = level.historia_puntos[sigue];
			if ( sigue == level.historia_nodos[sigue][destino] )
			{
				lugar = punto;
				sigue = -1;
			}
			if ( sigue != nodoMarca )
			{
				nodoMarca = sigue;
				if ( isDefined( m ) )
					historia_quitar_marca( m );
				m = historia_marca( lugar );
			}
			nuevo = "camina";
			if ( lugar[2] - player.origin[2] > 100 )
				nuevo = "sube";
			if ( nuevo != aviso )
			{
				aviso = nuevo;
				if ( aviso == "sube" )
					level.historia_ayuda setText( "Hay que subir: busca la escalera. Metros:" );
				else
					level.historia_ayuda setText( "Sigue la marca. Metros que faltan:" );
			}
			if ( metros != metrosAntes )
			{
				metrosAntes = metros;
				level.historia_numero setValue( metros );
			}
		}
		wait 0.4;
	}
	if ( isDefined( m ) )
		historia_quitar_marca( m );
	level.historia_numero.alpha = 0;
	level.historia_ayuda setText( "" );
	codolPrintLn( "HISTORIA_MISION: " + paso );
}

// La escalera de la azotea esta cerrada en este mapa: se sube desde la puerta.
// Solo mueve al jugador si arriba hay piso y espacio para estar de pie.
historia_subir( punto )
{
	player = historia_cerca( punto, 260 );
	if ( !isDefined( player ) )
		return;
	sitios = [];
	sitios[0] = ( 1474, 445, 580 );
	sitios[1] = ( 1484, 683, 580 );
	sitios[2] = ( 1608, 685, 580 );
	sitios[3] = ( 1604, 450, 580 );
	foreach ( sitio in sitios )
	{
		alto = sitio + ( 0, 0, 50 );
		bajo = sitio - ( 0, 0, 60 );
		piso = playerPhysicsTrace( alto, bajo );
		if ( piso[2] < alto[2] - 1 && piso[2] > bajo[2] + 1 )
		{
			player setOrigin( piso + ( 0, 0, 2 ) );
			codolPrintLn( "HISTORIA_MISION: azotea" );
			return;
		}
	}
	codolPrintLn( "HISTORIA_MISION: sinazotea" );
}

historia_usar( texto, ayuda, punto, radio, segundos, destino, paso )
{
	level.historia_objetivo setText( texto );
	mostrado = "";
	m = historia_marca( punto );
	tiempo = 0;
	while ( tiempo < segundos )
	{
		wait 0.1;
		player = historia_cerca( punto, radio );
		estado = "lejos";
		if ( isDefined( player ) )
			estado = "cerca";
		if ( estado != mostrado )
		{
			mostrado = estado;
			if ( estado == "cerca" )
				level.historia_ayuda setText( ayuda );
			else
				level.historia_ayuda setText( "Acercate a la marca" );
		}
		if ( isDefined( player ) && player useButtonPressed() )
			tiempo += 0.1;
		else
			tiempo = 0;
	}
	historia_quitar_marca( m );
	level.historia_ayuda setText( "" );
	codolPrintLn( "HISTORIA_MISION: " + paso );
}

historia_descarga( punto, radio, segundos )
{
	level.historia_objetivo setText( "3 de 5: defiende la oficina hasta llegar a 100" );
	level.historia_numero.alpha = 1;
	m = historia_marca( punto );
	hecho = 0;
	antes = -1;
	mostrado = "";
	while ( hecho < segundos )
	{
		cerca = isDefined( historia_cerca( punto, radio ) );
		if ( cerca )
			hecho += 0.25;
		estado = "lejos";
		if ( cerca )
			estado = "cerca";
		if ( estado != mostrado )
		{
			mostrado = estado;
			if ( cerca )
				level.historia_ayuda setText( "Copiando archivos (de 100)" );
			else
				level.historia_ayuda setText( "Copia en pausa: vuelve a la oficina" );
		}
		valor = int( hecho * 100 / segundos );
		if ( valor != antes )
		{
			antes = valor;
			level.historia_numero setValue( valor );
		}
		wait 0.25;
	}
	historia_quitar_marca( m );
	level.historia_numero.alpha = 0;
	level.historia_ayuda setText( "" );
	codolPrintLn( "HISTORIA_MISION: descarga" );
}

historia_explosion( punto )
{
	level endon( "survival_over" );
	wait 8;
	playFx( level.survival_chopper_explosion, punto );
	earthquake( 0.6, 1.5, punto, 3000 );
}

historia_datos()
{
	d = [];
	d[0] = "1269 -1860 64 7 7 7 145 74 66";
	d[1] = "1648 -1860 66 9 9 9 150 79 69";
	d[2] = "1655 -1964 66 1 1 1 153 82 72";
	d[3] = "1412 -1971 202 2 2 2 160 89 79";
	d[4] = "1378 -1853 202 3 3 3 163 92 82";
	d[5] = "1670 -1850 202 4 4 4 171 99 90";
	d[6] = "1674 -1761 226 5 5 5 173 102 92";
	d[7] = "1255 -1439 64 14 14 14 134 63 55";
	d[8] = "1606 -1439 66 13 13 13 140 69 59";
	d[9] = "1663 -1784 66 11 11 8 148 77 67";
	d[10] = "1421 -1645 66 12 12 12 143 72 64";
	d[11] = "1559 -1691 66 12 12 8 145 74 65";
	d[12] = "1452 -1516 66 7 7 7 140 68 60";
	d[13] = "1635 -1280 65 16 16 16 136 65 54";
	d[14] = "1289 -1277 64 17 17 15 130 59 51";
	d[15] = "1373 -1120 64 153 153 155 128 56 46";
	d[16] = "1543 -1161 65 15 15 15 132 61 51";
	d[17] = "1182 -1172 66 154 154 154 126 55 49";
	d[18] = "540 -1364 64 308 253 22 120 67 66";
	d[19] = "-105 -1250 68 37 37 305 104 59 83";
	d[20] = "1052 -1304 65 154 154 153 130 58 52";
	d[21] = "959 -1521 68 22 7 7 132 71 63";
	d[22] = "780 -1428 64 18 20 20 127 66 60";
	d[23] = "712 -1519 63 18 22 22 126 69 62";
	d[24] = "636 -1989 129 30 23 23 133 81 75";
	d[25] = "282 -2020 134 31 31 30 127 82 80";
	d[26] = "-207 -2003 198 27 27 25 123 79 92";
	d[27] = "-220 -1626 60 28 28 32 112 69 87";
	d[28] = "-249 -1158 77 35 37 19 100 57 87";
	d[29] = "-394 -1305 74 28 28 28 106 62 92";
	d[30] = "444 -1698 110 33 33 23 125 75 71";
	d[31] = "129 -1732 81 34 307 30 118 73 79";
	d[32] = "-12 -1516 64 34 34 306 112 68 81";
	d[33] = "355 -1521 62 307 307 23 119 70 72";
	d[34] = "-130 -1458 62 28 19 32 109 65 85";
	d[35] = "-401 -864 108 36 36 36 92 53 92";
	d[36] = "-388 -531 110 40 40 40 84 45 84";
	d[37] = "-168 -877 103 36 38 247 94 50 85";
	d[38] = "-157 -595 104 39 39 39 92 43 81";
	d[39] = "-128 -257 116 40 99 99 83 34 73";
	d[40] = "-324 -312 110 41 39 39 78 39 78";
	d[41] = "-343 -49 125 42 40 40 71 46 85";
	d[42] = "-300 249 175 43 41 41 63 54 92";
	d[43] = "-329 429 224 45 45 45 58 52 95";
	d[44] = "-680 440 235 45 45 45 62 56 99";
	d[45] = "-416 572 230 46 47 47 54 48 91";
	d[46] = "-482 812 240 48 48 48 48 52 94";
	d[47] = "-339 1037 239 48 78 78 44 36 79";
	d[48] = "-496 1210 249 53 49 49 38 42 84";
	d[49] = "-256 1184 232 48 77 77 44 35 78";
	d[50] = "-326 1414 236 241 49 49 46 42 84";
	d[51] = "-309 1770 232 55 314 314 39 49 91";
	d[52] = "-529 1450 276 53 77 77 36 45 87";
	d[53] = "-642 1359 250 304 48 48 32 47 89";
	d[54] = "-498 1712 252 55 241 241 39 51 94";
	d[55] = "-481 2025 250 56 51 51 31 57 99";
	d[56] = "-493 2155 245 57 55 55 28 60 102";
	d[57] = "-641 2123 254 58 56 56 24 64 106";
	d[58] = "-753 1934 254 192 57 57 18 69 112";
	d[59] = "-934 1949 254 60 192 192 14 74 116";
	d[60] = "-925 2192 390 61 59 59 7 81 124";
	d[61] = "-813 2168 390 62 62 62 4 83 126";
	d[62] = "-673 2132 390 62 187 187 0 79 122";
	d[63] = "-703 1518 414 187 210 210 16 64 106";
	d[64] = "-594 1558 413 63 63 63 19 67 109";
	d[65] = "-58 1924 224 67 315 72 42 53 92";
	d[66] = "-180 1466 229 314 77 77 47 40 83";
	d[67] = "-139 2109 229 56 65 65 37 59 97";
	d[68] = "4 2177 236 67 67 67 41 63 101";
	d[69] = "126 2040 236 67 71 71 44 60 97";
	d[70] = "166 2256 236 68 69 69 45 66 103";
	d[71] = "108 1908 224 65 197 197 46 57 94";
	d[72] = "124 1821 224 65 73 73 47 50 87";
	d[73] = "365 1816 127 72 198 198 54 43 80";
	d[74] = "332 1380 137 198 81 81 65 32 69";
	d[75] = "204 1503 125 76 76 198 64 36 75";
	d[76] = "150 1142 146 77 79 88 55 27 67";
	d[77] = "-151 1174 214 49 78 76 47 33 75";
	d[78] = "161 975 148 77 79 88 56 23 66";
	d[79] = "318 796 129 78 94 94 62 17 61";
	d[80] = "199 770 131 79 79 79 65 20 64";
	d[81] = "365 1295 137 74 86 82 67 30 67";
	d[82] = "633 1322 137 81 107 107 74 36 60";
	d[83] = "548 1421 151 82 82 82 77 40 63";
	d[84] = "337 1411 273 83 83 83 84 46 69";
	d[85] = "335 1153 273 84 84 84 90 52 76";
	d[86] = "444 1173 137 81 87 87 71 26 64";
	d[87] = "541 1158 137 88 88 88 69 24 61";
	d[88] = "529 984 156 76 90 90 65 19 57";
	d[89] = "720 1049 141 88 90 90 70 20 57";
	d[90] = "641 925 164 88 91 91 68 16 54";
	d[91] = "718 717 144 90 92 105 74 10 48";
	d[92] = "611 492 139 93 289 287 75 4 50";
	d[93] = "595 655 144 94 92 91 71 8 52";
	d[94] = "398 661 139 79 93 93 66 13 57";
	d[95] = "134 589 136 80 94 94 70 20 63";
	d[96] = "64 350 136 95 101 101 77 21 67";
	d[97] = "-3 86 136 96 96 98 83 28 71";
	d[98] = "-72 -61 134 97 97 122 88 32 67";
	d[99] = "-143 -137 136 39 184 98 86 31 70";
	d[100] = "264 465 140 79 101 101 71 20 66";
	d[101] = "291 229 136 100 92 102 77 14 60";
	d[102] = "618 335 143 92 92 103 79 8 51";
	d[103] = "972 449 135 102 102 104 89 17 42";
	d[104] = "1331 662 132 105 114 183 90 23 31";
	d[105] = "958 806 139 91 91 104 80 17 42";
	d[106] = "931 1114 132 107 105 105 86 25 49";
	d[107] = "897 1307 129 82 106 113 81 30 53";
	d[108] = "1145 1375 133 107 107 109 87 36 57";
	d[109] = "1411 1349 136 108 113 113 94 39 51";
	d[110] = "1538 1127 136 111 111 111 99 35 46";
	d[111] = "1491 955 136 112 112 112 95 30 41";
	d[112] = "1315 855 134 105 114 104 90 25 36";
	d[113] = "1236 1125 135 107 112 112 91 32 43";
	d[114] = "1155 641 121 105 286 104 87 18 36";
	d[115] = "1140 404 135 114 116 104 93 24 40";
	d[116] = "1016 241 152 102 102 115 90 18 45";
	d[117] = "684 256 152 102 102 116 82 11 53";
	d[118] = "649 -34 152 102 102 120 89 17 51";
	d[119] = "800 -52 152 123 118 118 92 21 55";
	d[120] = "643 -229 152 118 118 146 94 22 46";
	d[121] = "502 1 143 123 123 118 86 19 55";
	d[122] = "296 -239 133 101 101 124 89 26 57";
	d[123] = "454 203 138 101 102 102 81 13 57";
	d[124] = "662 -467 156 122 120 149 100 28 46";
	d[125] = "749 -598 109 124 124 149 104 33 44";
	d[126] = "365 -451 136 122 120 124 94 31 53";
	d[127] = "83 -441 136 98 126 126 98 38 60";
	d[128] = "341 -559 136 126 126 126 97 34 56";
	d[129] = "404 -663 144 128 128 128 100 37 59";
	d[130] = "398 -811 200 129 129 129 104 41 63";
	d[131] = "223 -785 272 130 130 130 109 46 68";
	d[132] = "131 -795 272 246 131 131 108 48 70";
	d[133] = "142 -573 272 132 132 132 114 54 76";
	d[134] = "-10 -569 272 135 133 133 111 58 80";
	d[135] = "-23 -897 272 248 246 246 103 54 76";
	d[136] = "145 -917 272 135 132 132 107 52 73";
	d[137] = "239 -729 136 128 128 128 102 39 61";
	d[138] = "144 -731 136 137 137 137 105 42 64";
	d[139] = "69 -531 136 127 127 127 100 41 63";
	d[140] = "17 -801 136 138 138 138 108 45 67";
	d[141] = "17 -913 136 140 140 140 111 48 70";
	d[142] = "728 -897 89 125 125 125 111 40 52";
	d[143] = "444 -1085 96 142 142 142 120 49 61";
	d[144] = "262 -921 107 145 145 143 118 54 67";
	d[145] = "184 -908 136 141 141 144 115 52 69";
	d[146] = "708 -277 135 120 120 147 96 24 44";
	d[147] = "941 -288 125 146 146 148 102 30 38";
	d[148] = "1195 -325 86 147 147 156 108 37 32";
	d[149] = "1027 -447 92 124 124 151 109 38 36";
	d[150] = "1069 -622 77 125 125 151 112 41 37";
	d[151] = "1275 -422 75 148 148 156 112 40 30";
	d[152] = "1322 -550 71 151 151 156 115 44 32";
	d[153] = "1231 -885 64 154 154 152 121 49 40";
	d[154] = "1108 -816 66 150 150 152 117 46 40";
	d[155] = "1323 -911 71 152 152 152 124 53 41";
	d[156] = "1404 -357 69 148 148 157 114 42 26";
	d[157] = "1454 -224 69 156 156 162 117 46 23";
	d[158] = "1350 -155 96 157 157 157 121 49 26";
	d[159] = "1318 -10 152 161 161 161 120 52 25";
	d[160] = "1479 106 124 182 182 163 113 46 17";
	d[161] = "1334 156 126 182 182 160 116 48 21";
	d[162] = "1544 -21 109 160 160 163 117 49 17";
	d[163] = "1773 166 137 182 182 164 112 45 9";
	d[164] = "1791 348 244 163 163 212 118 50 4";
	d[165] = "1507 363 308 212 212 212 125 58 4";
	d[166] = "1523 443 308 176 176 165 126 58 6";
	d[167] = "1790 451 308 177 177 166 127 60 12";
	d[168] = "1787 677 460 167 167 167 134 66 19";
	d[169] = "1608 685 580 168 168 170 140 72 23";
	d[170] = "1484 683 580 171 171 171 142 74 20";
	d[171] = "1474 445 580 214 214 214 136 68 14";
	d[172] = "1769 446 587 214 214 214 137 69 15";
	d[173] = "1796 763 580 172 172 172 145 77 23";
	d[174] = "1595 751 580 169 169 169 141 74 25";
	d[175] = "1509 677 308 178 178 281 122 54 12";
	d[176] = "1641 609 308 178 178 166 121 53 11";
	d[177] = "1657 485 308 176 176 166 124 56 9";
	d[178] = "1658 724 308 179 179 176 118 50 14";
	d[179] = "1783 725 308 180 180 178 114 47 17";
	d[180] = "1780 458 140 181 181 181 106 39 22";
	d[181] = "1649 457 140 207 207 182 103 35 19";
	d[182] = "1623 272 143 181 181 163 108 40 14";
	d[183] = "1500 664 140 104 104 207 95 27 27";
	d[184] = "210 -36 127 101 101 122 84 21 62";
	d[185] = "325 -1153 96 143 143 143 124 52 64";
	d[186] = "-596 1807 419 64 64 64 25 73 115";
	d[187] = "-696 1902 398 62 63 63 6 74 116";
	d[188] = "1794 -151 75 276 276 276 121 53 18";
	d[189] = "266 -559 272 131 131 131 115 52 74";
	d[190] = "1509 481 140 183 183 183 99 32 32";
	d[191] = "1304 305 138 104 104 104 100 32 40";
	d[192] = "-826 1940 254 59 58 58 16 71 114";
	d[193] = "-862 2159 254 192 192 192 22 77 119";
	d[194] = "243 -572 136 128 128 128 100 37 59";
	d[195] = "-145 9 136 99 99 98 90 35 70";
	d[196] = "-230 27 136 41 41 41 75 49 88";
	d[197] = "-6 1805 224 65 72 72 45 53 90";
	d[198] = "335 1493 126 73 74 74 62 35 72";
	d[199] = "839 1394 130 107 107 107 83 32 56";
	d[200] = "1510 852 135 111 111 111 97 33 44";
	d[201] = "1698 -337 68 156 156 156 121 50 34";
	d[202] = "688 1169 137 87 87 87 73 27 65";
	d[203] = "32 841 137 80 80 80 70 25 68";
	d[204] = "966 -877 304 257 257 257 125 54 65";
	d[205] = "1055 -1108 304 204 204 204 131 60 72";
	d[206] = "916 -1113 304 205 205 205 135 63 75";
	d[207] = "1628 653 140 183 183 181 98 30 24";
	d[208] = "722 1173 273 85 85 85 100 62 86";
	d[209] = "-815 1266 246 304 53 53 31 52 94";
	d[210] = "-842 1521 410 63 303 303 19 60 103";
	d[211] = "1603 384 308 212 212 212 123 55 1";
	d[212] = "1648 364 308 164 164 212 122 54 0";
	d[213] = "1605 413 627 211 211 211 131 64 9";
	d[214] = "1604 450 580 213 213 213 133 65 11";
	d[215] = "-753 2260 243 216 216 216 38 70 112";
	d[216] = "-466 2260 240 56 56 56 30 63 105";
	d[217] = "-77 2277 236 216 67 67 40 63 102";
	d[218] = "-41 2285 236 68 68 68 44 66 104";
	d[219] = "233 2311 236 70 70 70 48 68 105";
	d[220] = "-543 1898 254 58 57 57 24 70 112";
	d[221] = "-749 2153 254 57 57 57 27 67 109";
	d[222] = "-841 2217 254 193 193 193 24 78 121";
	d[223] = "-817 2069 390 61 61 61 6 86 128";
	d[224] = "-799 1891 390 223 223 223 11 90 133";
	d[225] = "-945 1891 390 224 224 224 14 94 136";
	d[226] = "-724 2217 390 62 62 62 3 82 124";
	d[227] = "-544 2207 426 62 62 62 4 83 126";
	d[228] = "-501 2195 390 231 231 231 9 84 127";
	d[229] = "-499 1917 390 230 230 230 9 84 127";
	d[230] = "-490 2061 390 233 233 233 5 81 123";
	d[231] = "-494 2153 390 230 230 230 8 83 126";
	d[232] = "-761 1891 390 187 187 187 8 75 118";
	d[233] = "-592 2053 390 62 187 187 3 78 121";
	d[234] = "-594 1958 391 62 187 187 5 76 119";
	d[235] = "-549 1465 414 64 64 64 21 69 112";
	d[236] = "-540 1850 452 186 186 186 27 75 117";
	d[237] = "-953 1421 248 304 304 304 30 55 97";
	d[238] = "-953 1195 255 209 209 209 35 56 98";
	d[239] = "-613 1615 256 241 241 241 43 51 93";
	d[240] = "-558 1833 256 54 54 54 42 55 97";
	d[241] = "-510 1593 256 52 50 50 40 48 91";
	d[242] = "-557 733 258 46 46 46 51 54 97";
	d[243] = "-551 1133 258 47 47 47 50 42 85";
	d[244] = "-156 529 230 43 43 43 64 57 101";
	d[245] = "-741 383 237 44 44 44 64 58 101";
	d[246] = "40 -804 272 135 132 132 106 51 73";
	d[247] = "-91 -887 122 37 37 248 96 52 83";
	d[248] = "-84 -884 319 247 135 135 101 56 78";
	d[249] = "-343 -2129 206 26 26 26 127 84 97";
	d[250] = "753 -2129 154 24 24 24 138 86 79";
	d[251] = "681 -1293 128 254 254 252 122 51 62";
	d[252] = "902 -1291 126 251 251 20 128 56 56";
	d[253] = "307 -1276 126 308 251 251 116 60 71";
	d[254] = "697 -1237 142 255 255 255 120 49 61";
	d[255] = "690 -1109 91 142 142 142 117 46 57";
	d[256] = "769 -970 87 142 142 142 114 42 54";
	d[257] = "775 -968 319 256 256 256 120 48 60";
	d[258] = "1181 -2001 64 0 0 0 149 78 70";
	d[259] = "1319 -2001 64 0 0 0 149 77 69";
	d[260] = "1357 -1993 66 261 261 261 152 81 73";
	d[261] = "1410 -1863 66 0 0 0 149 77 69";
	d[262] = "1695 -1993 202 5 5 5 174 103 93";
	d[263] = "1631 -1660 226 6 6 6 176 104 95";
	d[264] = "1439 -1668 226 263 263 263 181 109 100";
	d[265] = "1447 -1436 226 266 266 266 186 115 105";
	d[266] = "1624 -1436 227 263 263 263 181 110 101";
	d[267] = "1299 -1494 226 265 265 265 190 119 109";
	d[268] = "1298 -1415 226 265 265 265 190 118 109";
	d[269] = "1357 -1769 233 264 264 264 184 113 103";
	d[270] = "1695 -1367 226 266 266 266 184 113 103";
	d[271] = "1697 -1039 65 16 16 16 137 66 56";
	d[272] = "1809 -497 68 156 156 156 125 53 37";
	d[273] = "1809 -269 68 201 201 201 125 53 37";
	d[274] = "1243 -8 152 159 159 159 122 54 27";
	d[275] = "1354 228 197 161 161 161 118 51 24";
	d[276] = "1772 -36 112 163 163 163 118 50 15";
	d[277] = "1459 765 580 170 170 170 144 77 22";
	d[278] = "1805 427 308 167 167 167 128 60 13";
	d[279] = "1459 765 340 175 175 175 124 57 14";
	d[280] = "1805 765 308 179 179 179 116 48 18";
	d[281] = "1503 565 308 175 175 166 124 57 9";
	d[282] = "1418 556 308 281 281 281 127 59 11";
	d[283] = "1412 453 308 282 282 282 129 62 14";
	d[284] = "1408 635 308 282 282 282 129 61 13";
	d[285] = "1408 740 308 284 284 284 131 64 16";
	d[286] = "1040 626 127 288 288 114 87 15 39";
	d[287] = "710 520 153 92 92 288 78 7 48";
	d[288] = "935 589 141 287 287 286 84 13 42";
	d[289] = "459 469 148 92 289 92 79 0 54";
	d[290] = "303 1135 137 81 86 86 72 30 68";
	d[291] = "753 1441 137 82 82 82 78 41 64";
	d[292] = "753 1247 137 82 82 82 78 40 63";
	d[293] = "695 1226 273 208 208 208 102 64 87";
	d[294] = "438 1119 274 85 85 85 93 55 79";
	d[295] = "528 1119 274 294 294 294 95 57 81";
	d[296] = "753 1168 274 208 208 208 101 63 87";
	d[297] = "303 1167 274 85 85 85 91 53 77";
	d[298] = "-4 937 137 203 203 203 73 27 71";
	d[299] = "95 1585 133 75 75 75 67 40 79";
	d[300] = "433 1479 129 198 198 198 65 37 74";
	d[301] = "433 1969 131 73 73 73 58 47 84";
	d[302] = "303 1969 133 73 73 73 58 47 84";
	d[303] = "-848 1422 450 210 304 304 22 57 100";
	d[304] = "-847 1413 245 303 53 53 27 52 95";
	d[305] = "89 -1325 68 19 19 308 109 65 77";
	d[306] = "55 -1482 64 305 305 307 113 69 79";
	d[307] = "223 -1490 64 308 308 33 116 67 75";
	d[308] = "232 -1361 64 305 253 18 113 63 74";
	d[309] = "1793 733 140 207 207 207 103 35 28";
	d[310] = "1508 447 140 190 190 190 100 33 33";
	d[311] = "783 943 141 106 106 106 92 30 55";
	d[312] = "-389 1641 235 54 313 313 42 48 91";
	d[313] = "-297 1526 233 312 50 50 46 44 87";
	d[314] = "-228 1669 230 51 66 66 42 45 88";
	d[315] = "-157 1844 229 51 314 314 43 50 93";
	return d;
}

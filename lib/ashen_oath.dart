import 'dart:math' as math;
import 'package:dartchess/dartchess.dart' as dc;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Standalone alternate entry point for lichess-org/mobile. The rules remain in dartchess.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AshenOathApp());
}

const ink = Color(0xff080811);
const gold = Color(0xfff0cc88);
const violet = Color(0xffa690ff);
const red = Color(0xfff57a87);
const factions = ['AUREL', 'NOCTIS'];
Color faction(dc.Side side) => side == dc.Side.white ? gold : red;
String factionName(dc.Side side) => side == dc.Side.white ? factions.first : factions.last;
const roles = <dc.Role, String>{
  dc.Role.king: 'Sovereign', dc.Role.queen: 'Archon', dc.Role.rook: 'Bastion',
  dc.Role.bishop: 'Oracle', dc.Role.knight: 'Reaver', dc.Role.pawn: 'Acolyte',
};
final cells = [for (int r = 0; r < 8; r++) for (int c = 0; c < 8; c++) dc.Square.parse('${'abcdefgh'[c]}${r+1}')!];

class AshenOathApp extends StatelessWidget {
  const AshenOathApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'ASHEN OATH // The Hollow Crown', debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(useMaterial3: true).copyWith(
      scaffoldBackgroundColor: ink,
      colorScheme: const ColorScheme.dark(primary: gold, secondary: violet, surface: Color(0xff171326)),
    ), home: const Citadel(),
  );
}

class Citadel extends StatefulWidget {
  const Citadel({super.key});
  @override State<Citadel> createState() => _CitadelState();
}
class _CitadelState extends State<Citadel> with SingleTickerProviderStateMixin {
  late final AnimationController atmosphere = AnimationController(vsync: this, duration: const Duration(seconds: 14))..repeat();
  @override void dispose() { atmosphere.dispose(); super.dispose(); }
  void deploy(bool solo) => Navigator.of(context).push(PageRouteBuilder<void>(
    transitionDuration: const Duration(milliseconds: 650),
    pageBuilder: (_, __, ___) => Frontline(solo: solo),
    transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
  ));
  @override Widget build(BuildContext context) => Scaffold(body: Stack(fit: StackFit.expand, children: [
    CustomPaint(painter: Atmosphere(atmosphere)),
    SafeArea(child: LayoutBuilder(builder: (context, bounds) => SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(constraints: BoxConstraints(minHeight: math.max(0.0, bounds.maxHeight-48)), child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text('A R C H I V E   /   0 1', style: TextStyle(color: violet, fontSize: 11, letterSpacing: 4)),
          const SizedBox(height: 32),
          const Column(children: [
            Icon(Icons.auto_awesome, color: gold, size: 44), SizedBox(height: 16),
            FittedBox(child: Text('ASHEN OATH', style: TextStyle(fontFamily: 'serif', fontSize: 66, letterSpacing: 10, color: gold, fontWeight: FontWeight.w300))),
            Text('T H E   H O L L O W   C R O W N', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, letterSpacing: 2, color: Colors.white70)),
            SizedBox(height: 24), Text('Two orders. One ruined throne.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontStyle: FontStyle.italic)),
          ]),
          const SizedBox(height: 80),
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Command(title: 'ENTER THE RIFT', sub: 'Solo expedition  /  automated adversary', icon: Icons.bolt, onTap: () => deploy(true)),
            const SizedBox(height: 12),
            Command(title: 'RIVAL COVENANT', sub: 'Local duel  /  two commanders', icon: Icons.shield_outlined, onTap: () => deploy(false)),
            const SizedBox(height: 12),
            Command(title: 'FIELD CODEX', sub: 'Discover the six orders', icon: Icons.menu_book, onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const Codex()))),
            const SizedBox(height: 18),
            const Text('PRE-ALPHA  /  OFFLINE BUILD', textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, letterSpacing: 2, fontSize: 10)),
          ]),
        ],
      )),
    ))),
  ]));
}

class Command extends StatelessWidget {
  const Command({super.key, required this.title, required this.sub, required this.icon, required this.onTap});
  final String title, sub; final IconData icon; final VoidCallback onTap;
  @override Widget build(BuildContext context) => Material(
    color: const Color(0xdd171326), shape: const BeveledRectangleBorder(side: BorderSide(color: Color(0xff8a7048)), borderRadius: BorderRadius.all(Radius.circular(9))),
    child: InkWell(onTap: onTap, child: Padding(padding: const EdgeInsets.all(17), child: Row(children: [
      Icon(icon, color: gold), const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(color: gold, letterSpacing: 2, fontWeight: FontWeight.w600)),
        const SizedBox(height: 5), Text(sub, style: const TextStyle(color: Colors.white60, fontSize: 12)),
      ])), const Icon(Icons.chevron_right, color: gold),
    ]))),
  );
}

class Atmosphere extends CustomPainter {
  Atmosphere(this.clock): super(repaint: clock);
  final Animation<double> clock;
  @override void paint(Canvas canvas, Size s) {
    final rect = Offset.zero & s;
    canvas.drawRect(rect, Paint()..shader = const LinearGradient(begin: Alignment.topCenter,end: Alignment.bottomCenter,colors:[Color(0xff110e29),Color(0xff302044),ink]).createShader(rect));
    final center = Offset(s.width*.5,s.height*.35);
    canvas.drawCircle(center, s.width*.4, Paint()..shader = RadialGradient(colors:[gold.withValues(alpha:.14), Colors.transparent]).createShader(Rect.fromCircle(center:center,radius:s.width*.4)));
    final outline = Paint()..style=PaintingStyle.stroke..strokeWidth=.7..color=gold.withValues(alpha:.23);
    for (final k in [.25,.30,.34]) { canvas.drawCircle(center,s.width*k,outline); }
    for (int i=0;i<16;i++) {
      final a = i*math.pi/8+clock.value*math.pi/4;
      final p = center+Offset(math.cos(a),math.sin(a))*s.width*.34;
      canvas.drawCircle(p,2,Paint()..color=gold.withValues(alpha:.5));
    }
    for (int i=0;i<65;i++) {
      final x = ((i*73.71)%100)/100*s.width;
      final y = ((i*41.17/100+clock.value)%1)*s.height;
      canvas.drawCircle(Offset(x,y),1+(i%3)*.35,Paint()..color=violet.withValues(alpha:.15+(i%4)*.06));
    }
    // Ruined towers are procedural original artwork, not stock assets.
    for(int i=0;i<9;i++) {
      final x=s.width*i/8; final h=s.height*(.12+(i*19%13)/100);
      final p=Path()..moveTo(x-25,s.height)..lineTo(x-25,s.height-h)..lineTo(x-10,s.height-h-28)..lineTo(x+7,s.height-h)..lineTo(x+25,s.height)..close();
      canvas.drawPath(p,Paint()..color=const Color(0xff0c0a18));
    }
  }
  @override bool shouldRepaint(covariant Atmosphere oldDelegate)=>oldDelegate.clock!=clock;
}

class Codex extends StatelessWidget {
  const Codex({super.key});
  static const descriptions = <dc.Role,String>{
    dc.Role.king:'Moves to adjacent sectors. Protect the Sovereign at all costs.',
    dc.Role.queen:'Traverses straight or diagonal paths across the rift.',
    dc.Role.rook:'Controls entire straight corridors.',
    dc.Role.bishop:'Travels only along diagonal ley lines.',
    dc.Role.knight:'Leaps over units in an angled, two-plus-one pattern.',
    dc.Role.pawn:'Advances forward; strikes diagonally. Ascends upon reaching the far edge.',
  };
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('FIELD CODEX')),body:ListView(padding:const EdgeInsets.all(16),children:[
    for(final role in roles.keys) ListTile(leading:SizedBox(width:48,height:60,child:CustomPaint(painter:UnitPortrait(role,gold))),title:Text(roles[role]!,style:const TextStyle(color:gold)),subtitle:Text(descriptions[role]!)),
    const Padding(padding:EdgeInsets.all(16),child:Text('The rift follows classical chess movement rules. This pre-alpha uses the open-source dartchess rules library. No network play or analysis assistance.')),
  ]));
}

class Frontline extends StatefulWidget {
  const Frontline({super.key,required this.solo}); final bool solo;
  @override State<Frontline> createState()=>_FrontlineState();
}
class _FrontlineState extends State<Frontline> with SingleTickerProviderStateMixin {
  dc.Position pos=dc.Chess.initial;
  dc.Square? selected;
  dc.NormalMove? last;
  bool busy=false;
  String event='The rift is open.';
  final counts=<String,int>{};
  late final AnimationController pulse=AnimationController(vsync:this,duration:const Duration(milliseconds:550));
  @override void initState(){super.initState(); record();}
  @override void dispose(){pulse.dispose();super.dispose();}
  void record(){final k=pos.fen.split(' ').take(4).join(' ');counts[k]=(counts[k]??0)+1;}
  bool get drawn=>pos.halfmoves>=150 || counts.values.any((n)=>n>=5);
  bool get done=>pos.isGameOver||drawn;
  List<dc.NormalMove> options(dc.Square from,dc.Square to){
    if(pos.board.pieceAt(from)?.role==dc.Role.pawn && (to.name.endsWith('1')||to.name.endsWith('8'))){
      return [for(final r in [dc.Role.queen,dc.Role.rook,dc.Role.bishop,dc.Role.knight]) dc.NormalMove(from:from,to:to,promotion:r)].where(pos.isLegal).toList();
    }
    final move=dc.NormalMove(from:from,to:to); return pos.isLegal(move)?[move]:[];
  }
  Set<dc.Square> get targets=>selected==null?{}:{for(final to in cells) if(options(selected!,to).isNotEmpty) to};
  Future<void> tap(dc.Square square) async {
    if(done||busy||(widget.solo&&pos.turn==dc.Side.black))return;
    final moves=selected==null?<dc.NormalMove>[]:options(selected!,square);
    if(moves.isNotEmpty){
      dc.NormalMove? move=moves.first;
      if(moves.length>1){
        setState(()=>busy=true);
        move=await showDialog<dc.NormalMove>(context:context,builder:(ctx)=>AlertDialog(title:const Text('ASCENSION'),content:Column(mainAxisSize:MainAxisSize.min,children:[for(final m in moves) ListTile(title:Text(roles[m.promotion]!),onTap:()=>Navigator.pop(ctx,m))])));
        if(!mounted)return; setState(()=>busy=false);
      }
      if(move!=null){execute(move);if(widget.solo&&!done)await adversary();}return;
    }
    setState(()=>selected=pos.board.pieceAt(square)?.color==pos.turn?square:null);
  }
  void execute(dc.NormalMove move){
    if(!pos.isLegal(move)||done)return;
    final actor=pos.board.pieceAt(move.from)!;
    final target=pos.board.pieceAt(move.to);
    final before=pos;
    setState((){pos=pos.play(move);last=move;selected=null;record();
      final capture=target!=null&&target.color!=actor.color|| (actor.role==dc.Role.pawn&&move.from.name[0]!=move.to.name[0]);
      event=pos.isCheckmate?'The enemy throne has fallen.':pos.isCheck?'SOVEREIGN UNDER SIEGE':capture?'${roles[actor.role]} strikes.':'${roles[actor.role]} advances.';
    });
    if(before!=pos){pulse.forward(from:0);HapticFeedback.selectionClick();}
  }
  Future<void> adversary()async{
    setState(()=>busy=true);await Future<void>.delayed(const Duration(milliseconds:650));if(!mounted)return;
    final moves=[for(final entry in pos.legalMoves.entries)for(final to in entry.value.squares)...options(entry.key,to)];
    const value={dc.Role.pawn:1,dc.Role.knight:3,dc.Role.bishop:3,dc.Role.rook:5,dc.Role.queen:9,dc.Role.king:0};
    double score(dc.NormalMove m){final next=pos.play(m);if(next.isCheckmate)return 10000;final piece=pos.board.pieceAt(m.to);return (piece!=null&&piece.color!=pos.turn?(value[piece.role]??0)*10:0)+(m.promotion!=null?70:0)+(next.isCheck?3:0)+math.Random().nextDouble();}
    if(moves.isNotEmpty){ final ranked=[for(final m in moves)(move:m,score:score(m))]..sort((a,b)=>b.score.compareTo(a.score));execute(ranked.first.move); }
    if(mounted)setState(()=>busy=false);
  }
  @override Widget build(BuildContext context){
    final p=selected==null?null:pos.board.pieceAt(selected!);
    final status=done?(pos.isCheckmate?'${factionName(pos.turn==dc.Side.white?dc.Side.black:dc.Side.white)} PREVAILS':'THE RIFT FALLS SILENT'):busy?'THE ENEMY CONSIDERS': '${factionName(pos.turn)}  /  COMMAND PHASE';
    return Scaffold(body:SafeArea(child:Column(children:[
      Padding(padding:const EdgeInsets.symmetric(horizontal:10),child:Row(children:[IconButton(onPressed:()=>Navigator.maybePop(context),icon:const Icon(Icons.arrow_back,color:gold)),const Spacer(),const Text('THE RIFT',style:TextStyle(color:gold,letterSpacing:5,fontFamily:'serif',fontSize:18)),const Spacer(),IconButton(onPressed:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>const Codex())),icon:const Icon(Icons.menu_book,color:gold))])),
      Text(status,textAlign:TextAlign.center,style:TextStyle(color:done?gold:faction(pos.turn),letterSpacing:2,fontSize:13,fontWeight:FontWeight.w700)),
      const SizedBox(height:8),Text('CYCLE ${pos.fullmoves}',style:const TextStyle(color:Colors.white38,letterSpacing:3,fontSize:10)),
      Expanded(child:LayoutBuilder(builder:(context,b)=>GestureDetector(onTapUp:(d){final square=Projection(Size(b.maxWidth,b.maxHeight)).hit(d.localPosition);if(square!=null)tap(square);},child:CustomPaint(size:Size(b.maxWidth,b.maxHeight),painter:Arena(pos,selected,targets,last,pulse))))),
      Padding(padding:const EdgeInsets.fromLTRB(20,0,20,20),child:Container(width:double.infinity,padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:const Color(0xff171326),border:Border.all(color:gold.withValues(alpha:.45))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(p==null?'BATTLE TRANSMISSION':roles[p.role]!.toUpperCase(),style:const TextStyle(color:gold,letterSpacing:2,fontSize:13)),const SizedBox(height:8),Text(p==null?event:Codex.descriptions[p.role]!,style:const TextStyle(color:Colors.white70)),
        if(done) ...[const SizedBox(height:10),FilledButton(onPressed:()=>Navigator.pop(context),child:const Text('RETURN TO CITADEL'))],
      ]))),
    ])));
  }
}

// 8x8 legal topology rendered as a perspective-like diamond field; no notation or checker pattern.
class Projection {
  Projection(this.size):dx=math.min(size.width/17,size.height/10.8),dy=math.min(size.width/17,size.height/10.8)*.63;
  final Size size; final double dx,dy;
  Offset get origin=>Offset(size.width/2,size.height/2+dy*.6);
  Offset at(int c,int r)=>origin+Offset((c-r)*dx,(c+r-7)*dy);
  Offset square(dc.Square s)=>at(s.name.codeUnitAt(0)-97,7-(int.parse(s.name[1])-1));
  Path tile(Offset p)=>Path()..moveTo(p.dx,p.dy-dy)..lineTo(p.dx+dx,p.dy)..lineTo(p.dx,p.dy+dy)..lineTo(p.dx-dx,p.dy)..close();
  dc.Square? hit(Offset p){for(final s in cells){if(tile(square(s)).contains(p))return s;}return null;}
}
class Arena extends CustomPainter {
  Arena(this.pos,this.selected,this.targets,this.last,this.pulse):super(repaint:pulse);
  final dc.Position pos;final dc.Square? selected;final Set<dc.Square> targets;final dc.NormalMove? last;final Animation<double> pulse;
  @override void paint(Canvas canvas,Size size){
    final pr=Projection(size),rect=Offset.zero&size;
    canvas.drawRect(rect,Paint()..shader=const RadialGradient(colors:[Color(0xff241a39),ink],radius:.8).createShader(rect));
    for(int i=0;i<38;i++){final o=Offset(((i*97)%113)/113*size.width,((i*71)%127)/127*size.height);canvas.drawCircle(o,1,Paint()..color=violet.withValues(alpha:.2));}
    final ordered=[...cells]..sort((a,b)=>pr.square(a).dy.compareTo(pr.square(b).dy));
    for(final s in ordered){final p=pr.square(s),path=pr.tile(p);final active=targets.contains(s);final sel=selected==s;
      canvas.drawPath(path,Paint()..color=sel?const Color(0xff50456a):active?const Color(0xff46385f):const Color(0xff211d30));
      canvas.drawPath(path,Paint()..style=PaintingStyle.stroke..strokeWidth=(sel||active?1.6:0.7)..color=(sel?gold:active?violet:const Color(0xff5b4b70)));
      if(active){canvas.drawCircle(p,pr.dx*.12,Paint()..color=violet);}
    }
    for(final s in ordered){final unit=pos.board.pieceAt(s);if(unit==null)continue;var p=pr.square(s);
      if(last?.to==s&&pulse.isAnimating){final t=Curves.easeOutCubic.transform(pulse.value);p=Offset.lerp(pr.square(last!.from),p,t)!+Offset(0,-math.sin(t*math.pi)*pr.dx*.55);}
      drawUnit(canvas,p,pr.dx*.82,unit.role,faction(unit.color));
    }
    if(last!=null&&pulse.isAnimating){final p=pr.square(last!.to),t=pulse.value;canvas.drawOval(Rect.fromCenter(center:p,width:pr.dx*(1+3*t),height:pr.dy*(1+3*t)),Paint()..color=gold.withValues(alpha:(1-t)*.65)..style=PaintingStyle.stroke..strokeWidth=2);}
  }
  @override bool shouldRepaint(covariant Arena oldDelegate)=>true;
}

class UnitPortrait extends CustomPainter {
  UnitPortrait(this.role,this.color); final dc.Role role;final Color color;
  @override void paint(Canvas c,Size s)=>drawUnit(c,Offset(s.width/2,s.height*.83),s.width*.48,role,color);
  @override bool shouldRepaint(covariant UnitPortrait oldDelegate)=>oldDelegate.role!=role||oldDelegate.color!=color;
}
void drawUnit(Canvas c,Offset base,double u,dc.Role role,Color tint){
  c.save();c.translate(base.dx,base.dy);c.scale(u,u);
  final dark=Paint()..color=const Color(0xff100c20),edge=Paint()..color=tint..style=PaintingStyle.stroke..strokeWidth=.07;
  final solid=Paint()..color=tint;
  c.drawOval(Rect.fromCenter(center:Offset.zero,width:1.55,height:.55),Paint()..color=tint.withValues(alpha:.22));
  c.drawOval(Rect.fromCenter(center:Offset.zero,width:1.35,height:.42),edge);
  final h=role==dc.Role.pawn?1.04:role==dc.Role.king||role==dc.Role.queen?1.72:1.35;
  final body=Path()..moveTo(-.60,-.04)..lineTo(-.41,-h*.66)..lineTo(-.24,-h*.76)..lineTo(.24,-h*.76)..lineTo(.41,-h*.66)..lineTo(.60,-.04)..lineTo(.12,-.18)..lineTo(-.12,-.18)..close();
  c.drawPath(body,dark);c.drawPath(body,edge);
  c.drawLine(Offset(0,-h*.64),const Offset(0,-.17),edge);
  final head=Offset(0,-h*.88);c.drawCircle(head,.19,dark);c.drawCircle(head,.19,edge);
  c.drawLine(head+const Offset(-.10,.01),head+const Offset(.10,.01),Paint()..color=tint..strokeWidth=.045);
  switch(role){
    case dc.Role.king:
      final crown=Path()..moveTo(-.28,-h*.94)..lineTo(-.35,-h*1.14)..lineTo(-.10,-h*1.04)..lineTo(0,-h*1.23)..lineTo(.10,-h*1.04)..lineTo(.35,-h*1.14)..lineTo(.28,-h*.94)..close();c.drawPath(crown,solid);break;
    case dc.Role.queen:
      for(final sign in [-1,1]){final wing=Path()..moveTo(sign*.27,-h*.65)..lineTo(sign*.83,-h*1.12)..lineTo(sign*.56,-h*.35)..close();c.drawPath(wing,dark);c.drawPath(wing,edge);}c.drawCircle(Offset(0,-h*1.15),.13,solid);break;
    case dc.Role.rook:
      final shield=Path()..moveTo(-.68,-h*.72)..lineTo(-.29,-h*.62)..lineTo(-.29,-.18)..lineTo(-.68,-.08)..lineTo(-.93,-h*.40)..close();c.drawPath(shield,dark);c.drawPath(shield,edge);break;
    case dc.Role.bishop:
      c.drawLine(Offset(.62,-h*1.2),const Offset(.62,.06),edge);c.drawCircle(Offset(.62,-h*1.2),.15,edge);break;
    case dc.Role.knight:
      final blade=Path()..moveTo(.28,-.43)..lineTo(.94,-h*1.05)..lineTo(.76,-h*.35)..close();c.drawPath(blade,solid);break;
    case dc.Role.pawn:
      c.drawLine(Offset(.42,-h*.98),const Offset(.66,-.02),edge);c.drawCircle(Offset(.42,-h*.98),.06,solid);break;
  }
  c.restore();
}

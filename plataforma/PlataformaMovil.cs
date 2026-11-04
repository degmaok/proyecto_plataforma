using Godot;

[Tool]
public partial class PlataformaMovil : AnimatableBody2D
{
	private Vector2 _size = new Vector2(200, 32);

	[Export]
	public Vector2 Size
	{
		get => _size;
		set
		{
			_size = value;
			Actualizar();
		}
	}

	[Export] public Vector2 Desplazamiento = new Vector2(0, -200);
	[Export] public float Duracion = 2.0f;
	[Export] public float PausaExtremos = 0.5f;
	[Export] public bool EnBucle = true;

	private Vector2 _posInicial;
	private bool _desplazada = false;
	private Tween _tween;

	public override void _Ready()
	{
		Actualizar();
		_posInicial = Position;

		// En el editor la plataforma no se mueve
		if (Engine.IsEditorHint()) return;

		if (EnBucle)
			IniciarBucle();
	}

	private void IniciarBucle()
	{
		float dur = Mathf.Max(Duracion, 0.1f);

		_tween?.Kill();
		_tween = CreateTween();
		_tween.SetProcessMode(Tween.TweenProcessMode.Physics);
		_tween.SetLoops();

		// Va hacia el extremo
		_tween.TweenProperty(this, "position", _posInicial + Desplazamiento, dur)
			.SetTrans(Tween.TransitionType.Sine)
			.SetEase(Tween.EaseType.InOut);
		if (PausaExtremos > 0)
			_tween.TweenInterval(PausaExtremos);

		// Y vuelve al punto de partida
		_tween.TweenProperty(this, "position", _posInicial, dur)
			.SetTrans(Tween.TransitionType.Sine)
			.SetEase(Tween.EaseType.InOut);
		if (PausaExtremos > 0)
			_tween.TweenInterval(PausaExtremos);
	}

	// Para usarla con una palanca (cuando EnBucle está apagado)
	public void Alternar()
	{
		if (EnBucle) return;

		_desplazada = !_desplazada;
		Vector2 destino = _desplazada ? _posInicial + Desplazamiento : _posInicial;

		_tween?.Kill();
		_tween = CreateTween();
		_tween.SetProcessMode(Tween.TweenProcessMode.Physics);
		_tween.TweenProperty(this, "position", destino, Mathf.Max(Duracion, 0.1f))
			.SetTrans(Tween.TransitionType.Sine)
			.SetEase(Tween.EaseType.InOut);
	}

	private void Actualizar()
	{
		var col = GetNodeOrNull<CollisionShape2D>("CollisionShape2D");
		var rect = GetNodeOrNull<ColorRect>("ColorRect");
		if (col == null || rect == null) return;

		col.Shape = new RectangleShape2D { Size = _size };
		rect.Size = _size;
		rect.Position = -_size / 2;
	}
}

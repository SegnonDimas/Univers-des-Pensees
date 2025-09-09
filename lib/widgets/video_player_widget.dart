import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../models/video_post.dart';
import '../services/cache_service.dart';
import '../utils/app_colors.dart';

class VideoPlayerWidget extends StatefulWidget {
  final VideoPost videoPost;
  final bool showControls;
  final bool autoPlay;
  final double? aspectRatio;

  const VideoPlayerWidget({
    super.key,
    required this.videoPost,
    this.showControls = true,
    this.autoPlay = false,
    this.aspectRatio,
  });

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _isLoading = true;
  bool _hasError = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _initializeVideo() async {
    try {
      setState(() {
        _isLoading = true;
        _hasError = false;
      });

      // Vérifier d'abord le cache local
      final cacheService = CacheService.instance;
      String? videoSource = widget.videoPost.videoSource;
      
      if (videoSource == null) {
        throw Exception('Aucune source vidéo disponible');
      }

      // Si c'est une URL, vérifier le cache
      if (videoSource.startsWith('http')) {
        final cachedPath = await cacheService.getCachedVideoPath(widget.videoPost.id);
        if (cachedPath != null) {
          videoSource = cachedPath;
        } else {
          // Mettre en cache la vidéo en arrière-plan
          cacheService.cacheVideo(widget.videoPost);
        }
      }

      _controller = VideoPlayerController.networkUrl(
        Uri.parse(videoSource),
      );

      await _controller!.initialize();
      
      if (widget.autoPlay) {
        await _controller!.play();
      }

      setState(() {
        _isInitialized = true;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _hasError = true;
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _togglePlayPause() async {
    if (_controller == null || !_isInitialized) return;

    if (_controller!.value.isPlaying) {
      await _controller!.pause();
    } else {
      await _controller!.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Container(
        color: AppColors.surfaceVariant,
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Chargement de la vidéo...'),
            ],
          ),
        ),
      );
    }

    if (_hasError) {
      return Container(
        color: AppColors.surfaceVariant,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 48,
                color: AppColors.error,
              ),
              const SizedBox(height: 16),
              Text(
                'Erreur de chargement',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.error,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _errorMessage ?? 'Impossible de charger la vidéo',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _initializeVideo,
                child: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      );
    }

    if (!_isInitialized || _controller == null) {
      return Container(
        color: AppColors.surfaceVariant,
        child: const Center(
          child: Text('Vidéo non disponible'),
        ),
      );
    }

    return AspectRatio(
      aspectRatio: widget.aspectRatio ?? _controller!.value.aspectRatio,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Lecteur vidéo
          GestureDetector(
            onTap: widget.showControls ? _togglePlayPause : null,
            child: VideoPlayer(_controller!),
          ),
          
          // Contrôles
          if (widget.showControls)
            VideoControlsOverlay(
              controller: _controller!,
              onTogglePlayPause: _togglePlayPause,
            ),
        ],
      ),
    );
  }
}

class VideoControlsOverlay extends StatefulWidget {
  final VideoPlayerController controller;
  final VoidCallback onTogglePlayPause;

  const VideoControlsOverlay({
    super.key,
    required this.controller,
    required this.onTogglePlayPause,
  });

  @override
  State<VideoControlsOverlay> createState() => _VideoControlsOverlayState();
}

class _VideoControlsOverlayState extends State<VideoControlsOverlay> {
  bool _showControls = false;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_updateState);
    _updateState();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_updateState);
    super.dispose();
  }

  void _updateState() {
    if (mounted) {
      setState(() {
        _isPlaying = widget.controller.value.isPlaying;
      });
    }
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });
    
    // Masquer automatiquement les contrôles après 3 secondes
    if (_showControls) {
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _showControls = false;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggleControls,
      child: Container(
        color: _showControls ? Colors.black54 : Colors.transparent,
        child: _showControls
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Bouton play/pause central
                  IconButton(
                    icon: Icon(
                      _isPlaying ? Icons.pause : Icons.play_arrow,
                      size: 64,
                      color: Colors.white,
                    ),
                    onPressed: widget.onTogglePlayPause,
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Barre de progression
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: VideoProgressIndicator(
                      widget.controller,
                      allowScrubbing: true,
                      colors: VideoProgressColors(
                        playedColor: AppColors.primary,
                        bufferedColor: Colors.white30,
                        backgroundColor: Colors.white10,
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 10),
                  
                  // Informations de durée
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _formatDuration(widget.controller.value.position),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          _formatDuration(widget.controller.value.duration),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              )
            : const SizedBox.shrink(),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }
}
